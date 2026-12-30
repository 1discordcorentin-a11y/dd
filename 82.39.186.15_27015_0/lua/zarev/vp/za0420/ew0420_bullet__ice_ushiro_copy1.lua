-- oink.industries
-- lua source: lua/zarev/vp/za0420/ew0420_bullet__ice_ushiro_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.RandomAttr[1]
			r13 = (r5 * r5)
			r14 = (r4 * r4)
			r15 = (r2 * r2)
			r16 = fma(r8, r8, r13)
			r13 = fma(r6, r6, r14)
			r14 = fma(r7, r7, r15)
			r15 = fma(r11, r11, r16)
			r16 = fma(r9, r9, r13)
			r13 = sqrt(r15)
			r17 = fma(r10, r10, r14)
			r14 = sqrt(r16)
			r18 = mn(0.0, r12)
			r19 = sqrt(r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = (r13 > 0.0)
			r21 = (r14 > 0.0)
			r14 = A.ScaleAttr[1]
			r22 = (r19 > 0.0)
			r23 = r16
			r24 = r13
			r13 = r19
			r19 = r14
			if r20 then
				r25 = rsq(r15)
				r15 = r25
			else
				r15 = 0
			end
			r25 = r15
			if (not r20) then
				r25 = 0
			end
			K[24] = r25
			if r21 then
				r15 = rsq(r16)
				r23 = r15
			end
			if (not r21) then
				r24 = 0
			end
			K[26] = r24
			if r22 then
				r24 = rsq(r17)
				r17 = r24
			else
				r17 = 0
			end
			if (not r21) then
				r13 = 0
			end
			K[28] = r13
			r13 = (r18 + r14)
			if r20 then
				r14 = (r25 * r5)
				K[18] = r14
			else
				K[18] = 0
			end
			if r20 then
				r14 = (r25 * r8)
				K[15] = r14
			else
				K[15] = 0
			end
			if r21 then
				r14 = (r23 * r4)
				K[28] = r14
			end
			if r21 then
				r14 = (r23 * r6)
				K[26] = r14
			end
			if r21 then
				r14 = (r23 * r9)
				r19 = r14
			end
			K[30] = r19
			if r22 then
				r19 = (r17 * r2)
				K[22] = r19
			else
				K[22] = 0
			end
			if r22 then
				r19 = (r17 * r7)
				K[19] = r19
			else
				K[19] = 0
			end
			if r22 then
				r22 = (r17 * r10)
				K[25] = r22
			else
				K[25] = 0
			end
			if r20 then
				r20 = (r25 * r11)
				K[24] = r20
			end
			if (not r21) then
				K[30] = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r22 = A.RandomAttr[2]
			r17 = A.RandomAttr[3]
			r19 = A.EmtMat2Attr[4]
			r14 = A.EmtMat1Attr[4]
			r23 = A.EmtMat0Attr[4]
			r18 = (r9 * r21)
			r9 = (r6 * r21)
			r6 = (r4 * r21)
			r21 = fma(r10, r20, r18)
			r18 = fma(r7, r20, r9)
			r9 = fma(r2, r20, r6)
			r6 = fma(r11, r25, r21)
			r21 = (r12 + r22)
			r11 = (r22 + r17)
			r20 = (r12 + r17)
			r2 = fma(r8, r25, r18)
			r18 = fma(r5, r25, r9)
			r25 = fma(r21, 0.5, (-0.5))
			r21 = fma(r11, 0.5, (-0.5))
			r11 = fma(r20, 0.5, (-0.5))
			r20 = (r12 * 2.0)
			r5 = floor(r20)
			r20 = (r5 < 0.0)
			r9 = (r20 and 1.0 or 0.0)
			r20 = (r5 > 0.0)
			r5 = (r20 and 1.0 or 0.0)
			r20 = (r22 * 2.0)
			r8 = floor(r20)
			r20 = (0.0 - r9)
			r9 = (r20 + r5)
			r5 = (r17 * 2.0)
			r20 = floor(r5)
			r5 = (r3 + 0)
			r7 = (r3 + (-0.49000000953674316))
			r10 = (r3 + (-0.75999999046325684))
			r4 = fma(0, r5, 1)
			r24 = fma(0, r5, 1)
			r15 = fma(0, r5, 1)
			r5 = fma(r7, (-1.0370370043321542), 1)
			r16 = fma(r7, (-1.0370370043321542), 1)
			r26 = fma(r7, (-1.0370370043321542), 1)
			r7 = (r8 < 0.0)
			r27 = (r7 and 1.0 or 0.0)
			r7 = fma((-3), r10, 0.72000002861022949)
			r28 = fma((-3), r10, 0.72000002861022949)
			r29 = fma((-3), r10, 0.72000002861022949)
			r10 = (r8 > 0.0)
			r8 = (r10 and 1.0 or 0.0)
			r10 = (r20 < 0.0)
			r30 = (r10 and 1.0 or 0.0)
			K[27] = (r6 + r19)
			r19 = (r20 > 0.0)
			r20 = (r19 and 1.0 or 0.0)
			K[21] = (r2 + r14)
			r14 = (0.0 - r27)
			r27 = (r14 + r8)
			r14 = (r21 * 0.034906584769487381)
			r21 = (r3 >= 0)
			r8 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r30)
			r30 = (r21 + r20)
			r21 = (r3 >= 0.49000000953674316)
			r20 = (r21 and 1.0 or 0.0)
			r21 = (r25 * 0)
			r25 = fma(r8, (-1), 1)
			r2 = (0.0 - r20)
			r19 = fma(r8, r2, r8)
			r2 = fma(r8, (-1), 1)
			r6 = fma(r8, (-1), 1)
			r8 = (r11 * 0)
			r11 = fma(r24, r19, r25)
			r24 = (r3 >= 0.75999999046325684)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(r15, r19, r6)
			r15 = fma(r4, r19, r2)
			r4 = fma(r21, 2.0, 0)
			r21 = fma(r14, 2.0, (-0.087266460061073303))
			r14 = fma(r8, 2.0, 0)
			r8 = (0.0 - r25)
			r2 = fma(r20, r8, r20)
			r20 = (r27 * 0)
			r27 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r6 = (r30 * 0)
			r30 = (r3 >= 1)
			r3 = (r30 and 1.0 or 0.0)
			r30 = (r9 * 0)
			r9 = fma(r5, r2, r15)
			r15 = fma(r16, r2, r11)
			r11 = (0.0 - r3)
			r16 = fma(r25, r11, r25)
			r11 = fma(r26, r2, r24)
			r26 = (r4 * r20)
			K[23] = (r18 + r23)
			r23 = (r21 * r6)
			r18 = fma(r28, r16, r9)
			r9 = fma(r29, r16, r15)
			r15 = fma(r26, (-2.0), r4)
			r4 = (r20 * r27)
			r20 = (r6 * r8)
			r6 = fma(r23, (-2.0), r21)
			r23 = fma(r4, (-2.0), r27)
			r27 = (r14 * r30)
			r4 = fma(r20, (-2.0), r8)
			r20 = fma(r7, r16, r11)
			r16 = fma(r27, (-2.0), r14)
			r14 = A.ScaleAttr[3]
			r27 = (r30 * r19)
			r30 = A.ScaleAttr[2]
			r11 = (r22 + (-0.5))
			r22 = fma(r27, (-2.0), r19)
			r27 = (r17 + (-0.5))
			r17 = (r12 + (-0.5))
			r12 = fma(r11, 0, r4)
			r4 = fma(r27, 0, r22)
			r22 = fma(r17, 0.52359879016876221, r23)
			r23 = fma(r3, 0, r20)
			r20 = fma(r16, r1, r4)
			r4 = fma(r15, r1, r22)
			r22 = fma(r3, 0, r18)
			r18 = fma(r3, 0, r9)
			r9 = fma(r6, r1, r12)
			r6 = (r23 * r14)
			r14 = (r13 * r22)
			r22 = (r18 * r30)
			r30 = sin(r20)
			r18 = cos(r20)
			r20 = sin(r4)
			r13 = cos(r4)
			K[11] = (r6 * D[3][4])
			K[8] = (r22 * D[3][3])
			K[16] = sin(r9)
			K[29] = (r14 * D[3][2])
			r14 = cos(r9)
			r9 = (r20 * r18)
			r22 = (r30 * r13)
			r6 = (r30 * r20)
			r4 = (r18 * r13)
			r23 = (0.0 - r22)
			K[7] = fma(K[16], r9, r23)
			K[10] = (r14 * r20)
			K[9] = (r14 * r18)
			K[12] = (r14 * r30)
			K[20] = (r14 * r13)
			K[14] = fma(K[16], r6, r4)
			K[13] = fma(K[16], r4, r6)
			r6 = (0.0 - r9)
			K[17] = fma(K[16], r22, r6)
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r7)
			r7 = (K[8] * r5)
			r5 = (K[29] * r8)
			r8 = (r7 * K[7])
			r9 = (0.0 * r7)
			r10 = (r7 * K[10])
			r11 = (r7 * K[14])
			r7 = fma(r5, K[9], r8)
			r8 = fma(r5, K[12], r11)
			r11 = fma(K[13], r6, r7)
			r7 = (0.0 - r5)
			r12 = fma(K[16], r7, r10)
			r10 = fma(0.0, r5, r9)
			r9 = fma(K[17], r6, r8)
			r8 = (0.0 + r11)
			r11 = fma(K[20], r6, r12)
			r12 = fma(0.0, r6, r10)
			r10 = (0.0 + r9)
			r9 = (r8 * K[28])
			r6 = (r8 * K[26])
			r5 = (r8 * K[30])
			r8 = fma(r10, K[22], r9)
			r9 = (0.0 + r11)
			r11 = fma(r10, K[19], r6)
			r6 = fma(r10, K[25], r5)
			r5 = fma(r9, K[18], r8)
			r8 = (r12 + 1.0)
			r12 = fma(r9, K[15], r11)
			r11 = fma(r9, K[24], r6)
			r6 = fma(K[23], r8, r5)
			r5 = fma(K[21], r8, r12)
			r12 = fma(K[27], r8, r11)
			r11 = (r6 * W[10][1])
			r8 = (r6 * W[8][1])
			r9 = (r6 * W[11][1])
			r10 = (r6 * W[9][1])
			r6 = fma(r5, W[10][2], r11)
			r11 = fma(r5, W[8][2], r8)
			r8 = fma(r5, W[11][2], r9)
			r9 = fma(r5, W[9][2], r10)
			r10 = fma(r12, W[10][3], r6)
			r6 = fma(r12, W[8][3], r11)
			r11 = fma(r12, W[11][3], r8)
			r8 = fma(r12, W[9][3], r9)
			r9 = (r10 + W[10][4])
			r10 = (r6 + W[8][4])
			r6 = (r11 + W[11][4])
			r11 = (r8 + W[9][4])
			r3 = r10
			r4 = r11
			r1 = r9
			r2 = r6
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

