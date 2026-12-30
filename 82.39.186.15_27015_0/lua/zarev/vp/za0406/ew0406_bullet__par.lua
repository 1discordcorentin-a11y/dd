-- oink.industries
-- lua source: lua/zarev/vp/za0406/ew0406_bullet__par.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalDiffAttr[1]
			r2 = A.LocalDiffAttr[2]
			r7 = A.LocalDiffAttr[3]
			r8 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r11 = A.RandomAttr[2]
			r12 = (r3 + (-0.64999997615814209))
			r13 = (r5 * D[4][1])
			r14 = (r4 * 2.0)
			r15 = (r8 * D[4][1])
			r16 = floor(r14)
			r14 = fma(r2, D[4][2], r13)
			r13 = (r8 * D[6][1])
			r17 = (r8 * D[5][1])
			r8 = A.RandomAttr[3]
			r18 = (r5 * D[6][1])
			r19 = (r5 * D[5][1])
			r5 = fma(r7, D[4][3], r14)
			r14 = fma(r9, D[6][2], r13)
			r13 = fma(r9, D[5][2], r17)
			r17 = fma(r2, D[6][2], r18)
			r18 = fma(r2, D[5][2], r19)
			r19 = (r16 < 0.0)
			r2 = (r19 and 1.0 or 0.0)
			r19 = fma(r10, D[6][3], r14)
			r14 = (r16 > 0.0)
			r16 = (r14 and 1.0 or 0.0)
			r14 = (r11 * 2.0)
			r20 = floor(r14)
			r14 = fma(r9, D[4][2], r15)
			r15 = fma(r7, D[5][3], r18)
			r18 = (r3 + 0)
			r9 = (r8 * 2.0)
			r21 = fma(r7, D[6][3], r17)
			r17 = floor(r9)
			r9 = fma(r10, D[4][3], r14)
			r14 = (r3 >= 0)
			r7 = (r14 and 1.0 or 0.0)
			r14 = (r3 >= 0.64999997615814209)
			r22 = (r14 and 1.0 or 0.0)
			r14 = fma(r10, D[5][3], r13)
			r13 = (0.0 - r2)
			r2 = (r13 + r16)
			r13 = fma(r18, (-0.32307690191550997), 1)
			r16 = fma(r18, (-0.32307690191550997), 1)
			r18 = (r20 < 0.0)
			r10 = (r18 and 1.0 or 0.0)
			r18 = (r20 > 0.0)
			r20 = (r18 and 1.0 or 0.0)
			r18 = fma(r7, (-1), 1)
			r23 = (r17 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(r7, (-1), 1)
			r25 = (r17 > 0.0)
			r17 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r22)
			r26 = fma(r7, r25, r7)
			r7 = (0.0 - r10)
			r10 = (r7 + r20)
			r20 = (0.0 - r24)
			r24 = (r20 + r17)
			r17 = (r4 + r11)
			r20 = fma(r13, r26, r18)
			r13 = fma(r16, r26, r23)
			r23 = fma((-2.257142764694843), r12, 0.79000002145767212)
			r26 = (r11 + r8)
			r16 = fma(r17, 0.5, (-0.5))
			r17 = (r1 * (-0.0072315623172004625))
			r1 = fma((-2.257142764694843), r12, 0.79000002145767212)
			r12 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r7 = A.InitRotateAttr[3]
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = (r16 * 0)
			r16 = fma(r26, 0.5, (-0.5))
			r26 = exp2(r17)
			r17 = (r10 * 0)
			r10 = (0.0 - r3)
			r27 = fma(r22, r10, r22)
			r10 = fma(r25, 2.0, 0)
			r25 = (0.0 + r5)
			r5 = (0.0 + r21)
			r21 = (r16 * 0)
			r16 = (0.0 + r15)
			r15 = fma(r23, r27, r13)
			r23 = (r4 + r8)
			r13 = (r25 * r25)
			r22 = (r24 * 0)
			r24 = fma(r21, 2.0, 0)
			r21 = fma(r26, (-200.00019073504518), 200.00019073504518)
			r26 = (r10 * r17)
			r28 = (0 * r2)
			r2 = (r5 + 9.99999997E-07)
			r5 = fma(r16, r16, r13)
			r13 = fma(r23, 0.5, (-0.5))
			r23 = (r17 * r12)
			r17 = fma(r26, (-2.0), r10)
			r26 = (r24 * r22)
			r10 = (r22 * r18)
			r22 = fma(r2, r2, r5)
			r5 = (r13 * 0)
			r13 = rsq(r22)
			r22 = fma(r23, (-2.0), r12)
			r12 = fma(r26, (-2.0), r24)
			r24 = (r4 + (-0.5))
			K[16] = (r9 + D[4][4])
			r9 = fma(r5, 2.0, 0)
			r5 = fma(r10, (-2.0), r18)
			r18 = (r28 * r7)
			r10 = (r11 + (-0.5))
			r11 = fma(r24, 6.2831854820251465, r22)
			r22 = fma(r1, r27, r20)
			K[10] = (r14 + D[5][4])
			r14 = (0.0 - W[17][1])
			r1 = (K[16] + r14)
			r14 = fma(r18, (-2.0), r7)
			r18 = (r8 + (-0.5))
			r8 = fma(r10, 6.2831854820251465, r5)
			r10 = fma(r17, r21, r11)
			r17 = (r16 * r13)
			r16 = fma(r3, 0, r22)
			r22 = (0.0 - W[17][2])
			r11 = (K[10] + r22)
			r22 = (r1 * r1)
			r1 = fma(r18, 6.2831854820251465, r14)
			r18 = fma(r12, r21, r8)
			r12 = (r2 * r13)
			r2 = (0.0 - W[16][3])
			r8 = (r17 * r2)
			r2 = (r6 * r16)
			r6 = A.ScaleAttr[2]
			r16 = (r9 * r28)
			r28 = fma(r11, r11, r22)
			r22 = (r25 * r13)
			r13 = (0.0 - W[16][1])
			r25 = (r12 * r13)
			r13 = sin(r10)
			r11 = (0.0 - W[16][2])
			r14 = (0.0 - r8)
			r8 = fma(r12, r11, r14)
			r11 = fma(r16, (-2.0), r9)
			K[8] = (r19 + D[6][4])
			r19 = (0.0 - W[16][2])
			r9 = (r22 * r19)
			r19 = (0.0 - W[16][3])
			r16 = (0.0 - r25)
			r25 = fma(r22, r19, r16)
			r16 = cos(r10)
			r10 = (r8 * r8)
			r19 = fma(r11, r21, r1)
			r21 = (0.0 - W[17][3])
			r11 = (K[8] + r21)
			K[15] = (r2 * D[3][2])
			r2 = (0.0 - W[16][1])
			r21 = (0.0 - r9)
			r9 = fma(r17, r2, r21)
			r21 = cos(r18)
			r2 = fma(r3, 0, r15)
			r15 = fma(r25, r25, r10)
			r10 = fma(r11, r11, r28)
			r28 = sin(r18)
			r18 = cos(r19)
			r11 = fma(r9, r9, r15)
			r15 = (r2 * r6)
			r6 = rsq(r11)
			r11 = sin(r19)
			r19 = (r16 * r21)
			r2 = (r21 * r13)
			K[13] = (r15 * D[3][3])
			r15 = sqrt(r10)
			r10 = (r13 * r28)
			r3 = (r16 * r28)
			r28 = (r16 * r18)
			r16 = (r21 * r18)
			r21 = (r9 * r6)
			r9 = (r13 * r18)
			r18 = fma(r11, r19, r10)
			r10 = (0.0 - r3)
			r3 = fma(r11, r2, r10)
			r10 = (r8 * r6)
			r8 = (r22 * r28)
			r2 = (r25 * r6)
			r6 = (r17 * r21)
			r25 = (r17 * r28)
			r19 = (r12 * r28)
			K[12] = (r15 > 2.5)
			r28 = (0.0 - r11)
			r13 = fma(r10, r28, r8)
			r8 = (r17 * r18)
			r28 = (r22 * r18)
			r1 = (r12 * r18)
			r18 = (r12 * r10)
			r14 = (0.0 - r6)
			r6 = fma(r12, r2, r14)
			r14 = (r22 * r2)
			r12 = (0.0 - r11)
			r5 = fma(r2, r12, r25)
			r12 = fma(r2, r16, r8)
			r2 = fma(r10, r16, r28)
			r28 = (0.0 - r18)
			r18 = fma(r22, r21, r28)
			K[11] = fma(r6, r9, r13)
			r13 = (0.0 - r14)
			r22 = fma(r17, r10, r13)
			r17 = r14
			r14 = r15
			if K[12] then
				r17 = 10
			end
			K[18] = fma(r18, r9, r5)
			r5 = r17
			if K[12] then
				r10 = (1.0 / r17)
				r5 = r10
			end
			K[14] = fma(r6, r3, r2)
			r6 = (0.0 - r11)
			r11 = fma(r21, r6, r19)
			r19 = fma(r21, r16, r1)
			K[19] = fma(r18, r3, r12)
			r12 = mn(r15, 2.5)
			K[9] = fma(r22, r9, r11)
			K[20] = fma(r22, r3, r19)
			K[7] = K[19]
			if K[12] then
				r19 = mx(r15, 10)
				r14 = r19
			end
			K[17] = (r12 * 0.40000000000000002)
			if K[12] then
				r12 = (r14 * r5)
				K[7] = r12
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[15] * r5)
			r5 = (K[13] * r8)
			r8 = (K[11] * r5)
			r7 = (K[18] * r5)
			r6 = fma(K[14], r9, r8)
			r8 = fma(K[19], r9, r7)
			r7 = (0.0 + r6)
			r6 = (K[9] * r5)
			r5 = (0.0 + r8)
			r8 = fma(K[17], r7, K[16])
			r10 = fma(K[20], r9, r6)
			r9 = r8
			if K[12] then
				r8 = fma(r7, K[7], K[16])
				r9 = r8
			end
			r8 = fma(K[17], r5, K[10])
			r7 = r8
			if K[12] then
				r8 = fma(r5, K[7], K[10])
				r7 = r8
			end
			r8 = (0.0 + r10)
			r10 = (r9 * W[11][1])
			r5 = (r9 * W[10][1])
			r6 = (r9 * W[9][1])
			r11 = (r9 * W[8][1])
			r9 = fma(K[17], r8, K[8])
			r12 = r9
			if K[12] then
				r9 = fma(r8, K[7], K[8])
				r12 = r9
			end
			r9 = fma(r7, W[11][2], r10)
			r10 = fma(r7, W[10][2], r5)
			r5 = fma(r7, W[9][2], r6)
			r6 = fma(r7, W[8][2], r11)
			r11 = fma(r12, W[11][3], r9)
			r9 = fma(r12, W[10][3], r10)
			r10 = fma(r12, W[9][3], r5)
			r5 = fma(r12, W[8][3], r6)
			r6 = (r11 + W[11][4])
			r11 = (r9 + W[10][4])
			r9 = (r10 + W[9][4])
			r10 = (r5 + W[8][4])
			r3 = r10
			r4 = r9
			r1 = r11
			r2 = r6
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

