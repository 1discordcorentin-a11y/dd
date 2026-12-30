-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_impact_hit__hit_03.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r13 = (r5 > 0.0)
			r5 = r9
			if r11 then
				r9 = rsq(r2)
				r2 = r9
			else
				r2 = 0
			end
			r9 = r2
			if (not r11) then
				r9 = 0
			end
			K[29] = r9
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r11) then
				r5 = 0
			end
			K[22] = r5
			if r13 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = r10
			if r11 then
				r10 = (r9 * D[8][1])
				K[22] = r10
			end
			if r11 then
				r10 = (r9 * D[9][1])
				K[28] = r10
			else
				K[28] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[15] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[25] = r10
			if r11 then
				r11 = (r9 * D[10][1])
				K[29] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[24] = r2
			if (not r12) then
				K[24] = 0
			end
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[15] = 0
			end
			if (not r13) then
				r5 = 0
			end
			K[16] = r5
			if r13 then
				r12 = (r5 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[10] = r2
			if r13 then
				r2 = (r5 * D[9][3])
				K[23] = r2
			else
				K[23] = 0
			end
			if r13 then
				r2 = (r5 * D[10][3])
				K[16] = r2
			end
			if (not r13) then
				K[10] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r12 = floor(r5)
			r5 = (r13 * 2.0)
			r11 = floor(r5)
			r5 = (r2 * 2.0)
			r8 = floor(r5)
			r5 = (r12 < 0.0)
			r9 = (r5 and 1.0 or 0.0)
			r5 = (r12 > 0.0)
			r12 = (r5 and 1.0 or 0.0)
			r5 = (r11 < 0.0)
			r10 = (r5 and 1.0 or 0.0)
			r5 = (r3 + 0)
			r6 = (r11 > 0.0)
			r11 = (r6 and 1.0 or 0.0)
			r6 = (r3 + (-0.12999999523162842))
			r7 = (0.0 - r9)
			r9 = (r7 + r12)
			r7 = (r3 >= 0)
			r12 = (r7 and 1.0 or 0.0)
			r7 = fma(r5, 9, 0)
			r15 = fma(r5, 9, 0)
			r16 = fma(r6, 0.22988511102015882, 1.1699999570846558)
			r17 = fma(r6, 0.22988511102015882, 1.1699999570846558)
			r18 = fma(r6, 0.22988511102015882, 1.1699999570846558)
			r6 = (0.0 - r10)
			r10 = (r6 + r11)
			r6 = (r4 + r13)
			r11 = (r13 + r2)
			r19 = (r4 + r2)
			r20 = (r3 >= 0.12999999523162842)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r5, 9, 0)
			r5 = fma(r6, 0.5, (-0.5))
			r6 = fma(r11, 0.5, (-0.5))
			r11 = fma(r19, 0.5, (-0.5))
			r19 = fma(r12, 0, 0)
			r22 = fma(r12, 0, 0)
			r23 = fma(r12, 0, 0)
			r24 = (r5 * 0)
			r5 = (r6 * 0)
			r6 = (r11 * 0)
			r11 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = (0.0 - r21)
			r28 = fma(r12, r27, r12)
			r27 = (r8 < 0.0)
			r12 = (r27 and 1.0 or 0.0)
			r27 = (r8 > 0.0)
			r8 = (r27 and 1.0 or 0.0)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = fma(r7, r28, r19)
			r19 = fma(r15, r28, r22)
			r22 = (0.0 - r12)
			r12 = (r22 + r8)
			r22 = fma(r20, r28, r23)
			r23 = (0.0 - r3)
			r28 = fma(r21, r23, r21)
			r21 = fma(r24, 2.0, 0)
			r24 = fma(r5, 2.0, 0)
			r5 = (r10 * 0)
			r10 = A.ScaleAttr[2]
			r23 = (r12 * 0)
			r12 = (r9 * 0)
			r9 = fma(r17, r28, r19)
			r19 = fma(r18, r28, r22)
			r18 = fma(r6, 2.0, 0)
			r6 = fma(r16, r28, r27)
			r27 = (r21 * r5)
			r28 = (r24 * r23)
			r16 = fma(r3, 1.3700000047683716, r9)
			r9 = fma(r3, 1.3700000047683716, r19)
			r19 = (r5 * r11)
			r5 = (r12 * r26)
			r22 = (r23 * r25)
			r23 = (r18 * r12)
			r12 = fma(r3, 1.3700000047683716, r6)
			r3 = fma(r27, (-2.0), r21)
			r27 = fma(r28, (-2.0), r24)
			r24 = fma(r19, (-2.0), r11)
			r11 = fma(r5, (-2.0), r26)
			r5 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r22, (-2.0), r25)
			r25 = (r13 + (-0.5))
			r13 = fma(r23, (-2.0), r18)
			r23 = A.ScaleAttr[3]
			r18 = (r14 * r12)
			r14 = fma(r5, 0, r11)
			r5 = A.ScaleAttr[4]
			r11 = fma(r2, 0, r24)
			r2 = fma(r25, 0, r4)
			r25 = A.LocalVecAttr[1]
			r4 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r12 = (r1 + D[2][4])
			r22 = (r16 * r10)
			r10 = fma(r13, r1, r14)
			r14 = fma(r3, r1, r11)
			r11 = fma(r27, r1, r2)
			r2 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r3 = (r12 * r12)
			r13 = cos(r10)
			K[27] = (r22 * D[3][3])
			r22 = sin(r14)
			r16 = cos(r14)
			r14 = (r3 * 0)
			r3 = sin(r10)
			r10 = (r9 * r23)
			r9 = cos(r11)
			K[8] = (r18 * D[3][2])
			r18 = sin(r11)
			r11 = (r14 * 0.5)
			r23 = (r11 * (-1))
			r11 = (r14 * 0.5)
			r26 = (r11 * 0)
			r11 = (r14 * 0.5)
			r14 = (r11 * 0)
			r11 = fma(r12, r25, r14)
			K[18] = (r10 * D[3][4])
			K[19] = (0.0 - r3)
			K[14] = (r13 * r9)
			K[17] = (r13 * r16)
			r10 = (r16 * r9)
			r25 = (r22 * r18)
			r14 = (r16 * r18)
			K[20] = (r13 * r18)
			r18 = fma(r12, r4, r23)
			r23 = (r22 * r9)
			K[7] = fma(r3, r10, r25)
			K[30] = (r13 * r22)
			r22 = fma(r12, r24, r26)
			r12 = (0.0 - r23)
			K[26] = fma(r3, r14, r12)
			r12 = fma(r11, r5, r2)
			r11 = (0.0 - r14)
			K[12] = fma(r3, r23, r11)
			r23 = fma(r18, r5, r27)
			K[11] = fma(r3, r25, r10)
			r25 = (r12 * D[4][1])
			r3 = (r12 * D[6][1])
			r10 = fma(r22, r5, r1)
			r1 = (r12 * D[5][1])
			r12 = fma(r23, D[4][2], r25)
			r25 = fma(r23, D[5][2], r1)
			r1 = fma(r10, D[4][3], r12)
			r12 = fma(r23, D[6][2], r3)
			r3 = fma(r10, D[5][3], r25)
			K[21] = (r1 + D[4][4])
			r1 = fma(r10, D[6][3], r12)
			K[9] = (r3 + D[5][4])
			K[13] = (r1 + D[6][4])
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
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[27] * r5)
			r5 = (K[8] * r8)
			r8 = (r6 * K[19])
			r9 = (K[18] * r7)
			r7 = fma(r5, K[14], r8)
			r8 = (r6 * K[17])
			r10 = fma(K[20], r9, r7)
			r7 = fma(r5, K[7], r8)
			r8 = (r6 * K[30])
			r11 = (0.0 + r10)
			r10 = (0.0 * r6)
			r6 = fma(K[26], r9, r7)
			r7 = fma(r5, K[12], r8)
			r8 = (r11 * K[22])
			r12 = fma(0.0, r5, r10)
			r10 = (0.0 + r6)
			r6 = fma(K[11], r9, r7)
			r7 = (r11 * K[28])
			r5 = fma(0.0, r9, r12)
			r12 = fma(r10, K[15], r8)
			r8 = (0.0 + r6)
			r6 = (r11 * K[29])
			r11 = fma(r10, K[25], r7)
			r7 = fma(r8, K[10], r12)
			r12 = (r5 + 1.0)
			r5 = fma(r10, K[24], r6)
			r6 = fma(r8, K[23], r11)
			r11 = fma(K[21], r12, r7)
			r7 = fma(r8, K[16], r5)
			r5 = fma(K[9], r12, r6)
			r6 = (r11 * W[10][1])
			r8 = (r11 * W[9][1])
			r10 = (r11 * W[8][1])
			r9 = (r11 * W[11][1])
			r11 = fma(K[13], r12, r7)
			r7 = fma(r5, W[10][2], r6)
			r6 = fma(r5, W[9][2], r8)
			r8 = fma(r5, W[8][2], r10)
			r10 = fma(r5, W[11][2], r9)
			r9 = fma(r11, W[10][3], r7)
			r7 = fma(r11, W[9][3], r6)
			r6 = fma(r11, W[8][3], r8)
			r8 = fma(r11, W[11][3], r10)
			r10 = (r9 + W[10][4])
			r9 = (r7 + W[9][4])
			r7 = (r6 + W[8][4])
			r6 = (r8 + W[11][4])
			r2 = r7
			r3 = r9
			r1 = r10
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

