-- oink.industries
-- lua source: lua/zarev/vp/za0223/ew0223_bullet__wind02.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = A.RandomAttr[1]
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = sqrt(r9)
			r11 = (r5 > 0.0)
			if r10 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = (r6 > 0.0)
			r6 = r2
			if (not r10) then
				r6 = 0
			end
			r2 = mn(0.0, r7)
			K[27] = r6
			if r11 then
				r12 = rsq(r8)
				r8 = r12
			else
				r8 = 0
			end
			r12 = (r2 + (-0.0))
			r2 = clamp(r12, 0.0, 1.0)
			r12 = r8
			if r5 then
				r8 = rsq(r9)
				r9 = r8
			else
				r9 = 0
			end
			r8 = r9
			if r10 then
				r9 = (r6 * D[8][1])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r9 = (r6 * D[9][1])
				K[8] = r9
			else
				K[8] = 0
			end
			if r10 then
				r10 = (r6 * D[10][1])
				K[27] = r10
			end
			if (not r11) then
				r12 = 0
			end
			K[29] = r12
			r10 = (r2 + r4)
			if (not r5) then
				r8 = 0
			end
			K[22] = r8
			if r11 then
				r4 = (r12 * D[8][2])
				K[18] = r4
			else
				K[18] = 0
			end
			if r11 then
				r4 = (r12 * D[9][2])
				K[21] = r4
			else
				K[21] = 0
			end
			if r5 then
				r4 = (r8 * D[8][3])
				K[17] = r4
			else
				K[17] = 0
			end
			if r5 then
				r4 = (r8 * D[9][3])
				K[20] = r4
			else
				K[20] = 0
			end
			if r11 then
				r11 = (r12 * D[10][2])
				K[29] = r11
			end
			if r5 then
				r5 = (r8 * D[10][3])
				K[22] = r5
			end
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r11 = (r7 * 2.0)
			r12 = floor(r11)
			r11 = (r3 + 0)
			r4 = (r7 + r5)
			r2 = (r5 + r8)
			r6 = (r7 + r8)
			r9 = fma(r4, 0.5, (-0.5))
			r4 = fma(r2, 0.5, (-0.5))
			r2 = fma(r6, 0.5, (-0.5))
			r6 = (r5 * 2.0)
			r13 = floor(r6)
			r6 = (r12 < 0.0)
			r14 = (r6 and 1.0 or 0.0)
			r6 = fma(r11, 0, 1)
			r15 = (r12 > 0.0)
			r12 = (r15 and 1.0 or 0.0)
			r15 = (r3 >= 0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r11, 0.50999999046325684, 0.49000000953674316)
			r17 = (r8 * 2.0)
			r18 = fma(r11, 0, 1)
			r11 = floor(r17)
			r17 = (0.0 - r14)
			r14 = (r17 + r12)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = (r9 * 0)
			r9 = A.ScaleAttr[3]
			r12 = (r13 < 0.0)
			r19 = (r12 and 1.0 or 0.0)
			r12 = (r13 > 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = fma(r16, (-1), 1)
			r20 = fma(r16, (-0.49000000953674316), 0.49000000953674316)
			r21 = fma(r16, (-1), 1)
			r22 = (0.0 - r16)
			r23 = fma(r3, r22, r16)
			r16 = (0.0 - r19)
			r19 = (r16 + r13)
			r13 = (r11 < 0.0)
			r16 = (r13 and 1.0 or 0.0)
			r13 = (r4 * 0)
			r4 = (r11 > 0.0)
			r11 = (r4 and 1.0 or 0.0)
			r4 = A.ScaleAttr[2]
			r22 = (r2 * 0)
			r2 = fma(r15, r23, r20)
			r15 = (0.0 - r16)
			r16 = (r15 + r11)
			r11 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r24 = fma(r6, r23, r12)
			r12 = fma(r18, r23, r21)
			r23 = fma(r17, 2.0, 0)
			r17 = fma(r13, 2.0, 0)
			r13 = fma(r22, 2.0, 0)
			r22 = fma(r3, 1, r24)
			r24 = fma(r3, 1, r2)
			r2 = fma(r3, 1, r12)
			r12 = A.ScaleAttr[4]
			r3 = (r19 * 0)
			r19 = (r16 * 0)
			r16 = (r14 * 0)
			r14 = (r10 * r22)
			r22 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r21 = (r2 * r9)
			r2 = (r24 * r4)
			r24 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r6 = (r1 + D[2][4])
			r25 = (r23 * r3)
			r26 = (r13 * r16)
			r27 = (r3 * r11)
			r3 = (r16 * r20)
			r16 = fma(r25, (-2.0), r23)
			r25 = (r17 * r19)
			r23 = (r19 * r15)
			r19 = fma(r26, (-2.0), r13)
			r26 = fma(r27, (-2.0), r11)
			r11 = fma(r3, (-2.0), r20)
			r20 = fma(r25, (-2.0), r17)
			r25 = fma(r23, (-2.0), r15)
			r15 = (r7 + (-0.5))
			r7 = (r8 + (-0.5))
			r8 = (r5 + (-0.5))
			r5 = ((-1) * r6)
			r23 = exp2(r5)
			r5 = fma((-1.4426950199999999), r23, 1.4426950199999999)
			r23 = (0.0 - r5)
			r5 = (r23 + r6)
			r23 = (r5 * 2)
			r5 = (r23 * 0)
			r23 = (r5 * 0)
			r17 = (r5 * (-1))
			r3 = (r5 * 0)
			r5 = ((-1) * r6)
			r6 = exp2(r5)
			r5 = fma(r6, (-2), 2)
			r6 = fma(r15, 0, r26)
			r15 = fma(r8, 0, r25)
			r25 = fma(r5, r22, r23)
			r23 = fma(r5, r10, r17)
			r10 = fma(r7, 6.2831854820251465, r11)
			K[10] = (r14 * D[3][2])
			r14 = fma(r5, r18, r3)
			r3 = fma(r16, r1, r6)
			r16 = fma(r20, r1, r15)
			r20 = fma(r23, r12, r4)
			r23 = fma(r19, r1, r10)
			K[15] = (r2 * D[3][3])
			r2 = fma(r25, r12, r24)
			K[14] = (r21 * D[3][4])
			r21 = fma(r14, r12, r9)
			r9 = cos(r3)
			r14 = sin(r3)
			r3 = cos(r23)
			r12 = (r2 * D[6][1])
			r25 = cos(r16)
			r24 = (r2 * D[4][1])
			r1 = sin(r16)
			r16 = (r2 * D[5][1])
			r2 = fma(r20, D[6][2], r12)
			r12 = fma(r20, D[4][2], r24)
			r24 = fma(r20, D[5][2], r16)
			K[9] = sin(r23)
			K[11] = (r3 * r9)
			K[16] = (r3 * r14)
			r23 = (r9 * r25)
			r16 = (r9 * r1)
			r9 = (r14 * r25)
			r20 = (r14 * r1)
			K[13] = (r3 * r25)
			r25 = (r3 * r1)
			r1 = fma(r21, D[6][3], r2)
			r2 = (0.0 - r16)
			K[25] = fma(K[9], r9, r2)
			K[24] = fma(K[9], r20, r23)
			K[19] = fma(K[9], r23, r20)
			r23 = (0.0 - r9)
			r9 = fma(K[9], r16, r23)
			r23 = fma(r21, D[4][3], r12)
			r12 = fma(r21, D[5][3], r24)
			K[30] = (0.0 - r25)
			K[7] = (0.0 - r9)
			K[23] = (r23 + D[4][4])
			K[28] = (r1 + D[6][4])
			K[26] = (r12 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.20000000298023224, r6)
			r6 = (K[10] * r8)
			r8 = (K[15] * r5)
			r5 = (K[14] * r7)
			r7 = (0.0 * r5)
			r9 = (0.0 - r5)
			r10 = (K[9] * r9)
			r9 = (K[16] * r5)
			r11 = (K[11] * r5)
			r5 = fma(r6, K[13], r10)
			r10 = fma(0.0, r6, r7)
			r7 = fma(K[19], r6, r11)
			r11 = fma(r6, K[25], r9)
			r6 = fma(r8, K[30], r5)
			r5 = fma(r8, K[7], r7)
			r7 = (0.0 - r8)
			r9 = fma(K[24], r7, r11)
			r7 = (0.0 - r8)
			r8 = fma(0.0, r7, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 + r5)
			r5 = (r10 * K[12])
			r7 = (r10 * K[27])
			r11 = (r10 * K[8])
			r10 = (0.0 + r9)
			r9 = fma(r6, K[18], r5)
			r5 = fma(r6, K[29], r7)
			r7 = fma(r6, K[21], r11)
			r11 = (r8 + 1.0)
			r8 = fma(r10, K[17], r9)
			r9 = fma(r10, K[22], r5)
			r5 = fma(r10, K[20], r7)
			r7 = fma(K[23], r11, r8)
			r8 = fma(K[28], r11, r9)
			r9 = fma(K[26], r11, r5)
			r5 = (r7 * W[9][1])
			r11 = (r7 * W[11][1])
			r10 = (r7 * W[10][1])
			r6 = (r7 * W[8][1])
			r7 = fma(r9, W[9][2], r5)
			r5 = fma(r9, W[11][2], r11)
			r11 = fma(r9, W[10][2], r10)
			r10 = fma(r9, W[8][2], r6)
			r6 = fma(r8, W[9][3], r7)
			r7 = fma(r8, W[11][3], r5)
			r5 = fma(r8, W[10][3], r11)
			r11 = fma(r8, W[8][3], r10)
			r8 = (r6 + W[9][4])
			r6 = (r7 + W[11][4])
			r7 = (r5 + W[10][4])
			r5 = (r11 + W[8][4])
			r2 = r5
			r3 = r8
			r1 = r7
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

