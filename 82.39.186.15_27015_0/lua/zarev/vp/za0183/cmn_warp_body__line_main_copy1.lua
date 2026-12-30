-- oink.industries
-- lua source: lua/zarev/vp/za0183/cmn_warp_body__line_main_copy1.lua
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.ScaleAttr[1]
			r13 = (r4 * r4)
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = fma(r6, r6, r13)
			r13 = fma(r7, r7, r14)
			r14 = A.RandomAttr[1]
			r17 = fma(r8, r8, r15)
			r15 = fma(r9, r9, r16)
			r16 = fma(r10, r10, r13)
			r13 = sqrt(r15)
			r18 = fma(r11, r11, r17)
			r19 = sqrt(r16)
			r20 = sqrt(r18)
			r21 = (r13 > 0.0)
			r13 = (r19 > 0.0)
			r22 = (r20 > 0.0)
			r23 = mn(0.0, r14)
			r24 = r15
			r25 = r19
			r19 = r17
			r17 = r20
			r20 = r18
			if r21 then
				r26 = rsq(r15)
				r24 = r26
			end
			r26 = r24
			if r13 then
				r15 = rsq(r16)
				r25 = r15
			end
			if (not r21) then
				r19 = 0
			end
			K[9] = r19
			if r22 then
				r19 = rsq(r18)
				r18 = r19
			else
				r18 = 0
			end
			if (not r21) then
				r17 = 0
			end
			r19 = (r23 + (-0.0))
			r23 = clamp(r19, 0.0, 1.0)
			K[18] = r17
			if (not r22) then
				r20 = 0
			end
			K[27] = r20
			r20 = (r23 + r12)
			if r21 then
				r23 = (r24 * r4)
				K[18] = r23
			end
			if r21 then
				r23 = (r24 * r6)
				K[9] = r23
			end
			if r21 then
				r21 = (r24 * r9)
				K[17] = r21
			else
				K[17] = 0
			end
			if r13 then
				r21 = (r25 * r2)
				K[21] = r21
			else
				K[21] = 0
			end
			if r13 then
				r21 = (r25 * r7)
				K[14] = r21
			else
				K[14] = 0
			end
			if r13 then
				r21 = (r25 * r10)
				r26 = r21
			end
			K[31] = r26
			if r22 then
				r26 = (r18 * r5)
				K[15] = r26
			else
				K[15] = 0
			end
			if r22 then
				r26 = (r18 * r8)
				K[29] = r26
			else
				K[29] = 0
			end
			if r22 then
				r22 = (r18 * r11)
				K[27] = r22
			end
			if (not r13) then
				K[31] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.ScaleAttr[4]
			r22 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r21 = (r1 + D[2][4])
			r25 = A.RandomAttr[2]
			r24 = A.RandomAttr[3]
			r23 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r19 = (r14 * 2.0)
			r15 = floor(r19)
			r19 = (r21 * (-0.014499555797527194))
			r16 = exp2(r19)
			r19 = fma((-99.499256401085219), r16, 99.499256401085219)
			r16 = (0.0 - r19)
			r19 = (r21 + r16)
			r16 = (r19 * 100.00009536752259)
			r19 = (r16 * 0)
			r16 = (r19 * 0)
			r27 = (r19 * (-1))
			r28 = (r19 * 0)
			r19 = (r21 * (-0.014499555797527194))
			r21 = exp2(r19)
			r19 = fma(r21, (-100.00009536752259), 100.00009536752259)
			r21 = fma(r19, r23, r16)
			r23 = A.EmtMat1Attr[4]
			r16 = fma(r19, r12, r27)
			r27 = fma(r19, r17, r28)
			r19 = A.EmtMat0Attr[4]
			r28 = fma(r21, r13, r22)
			r22 = fma(r16, r13, r18)
			r16 = fma(r27, r13, r26)
			r26 = (r15 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (r25 * 2.0)
			r13 = (r15 > 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = A.EmtMat2Attr[4]
			r18 = (r28 * r4)
			r4 = floor(r26)
			r26 = (r28 * r6)
			r6 = (r28 * r9)
			r28 = (r24 * 2.0)
			r9 = (r3 + 0)
			r21 = floor(r28)
			r28 = fma(r22, r2, r18)
			r18 = fma(r22, r7, r26)
			r26 = (0.0 - r27)
			r27 = (r26 + r15)
			r26 = fma(r22, r10, r6)
			r22 = fma(r9, 0, 1)
			r6 = fma(r16, r5, r28)
			r5 = fma(r16, r8, r18)
			r18 = fma(r9, 0, 1)
			r8 = (r4 < 0.0)
			r28 = (r8 and 1.0 or 0.0)
			r8 = fma(r16, r11, r26)
			r11 = (r4 > 0.0)
			r4 = (r11 and 1.0 or 0.0)
			K[28] = (r6 + r19)
			K[26] = (r5 + r23)
			r5 = fma(r9, 1.5, 1)
			r9 = (r21 < 0.0)
			r23 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r28)
			r28 = (r9 + r4)
			r4 = (0.0 - W[17][1])
			r9 = (K[28] + r4)
			K[22] = (r8 + r13)
			r13 = (0.0 - W[17][2])
			r8 = (K[26] + r13)
			r13 = (r21 > 0.0)
			r21 = (r13 and 1.0 or 0.0)
			r13 = (r9 * r9)
			r4 = (0.0 - W[17][3])
			r19 = (K[22] + r4)
			r4 = (0.0 - r23)
			r23 = (r4 + r21)
			r21 = (r25 + r24)
			r4 = (r3 >= 0)
			r6 = (r4 and 1.0 or 0.0)
			r4 = fma(r8, r8, r13)
			r13 = (r14 + r25)
			r11 = fma(r21, 0.5, (-0.5))
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = fma(r19, r19, r4)
			r4 = fma(r13, 0.5, (-0.5))
			r13 = rsq(r21)
			r21 = (r11 * 0)
			r11 = fma(r6, (-1), 1)
			r16 = (r14 + r24)
			r26 = (r4 * 0)
			r4 = A.InitRotateAttr[1]
			r10 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r7 = fma(r6, (-1), 1)
			r2 = fma(r6, (-1), 1)
			r17 = (0.0 - r3)
			r12 = fma(r6, r17, r6)
			r6 = (0.0 - r13)
			K[24] = (r9 * r6)
			r6 = (0.0 - r13)
			K[20] = (r8 * r6)
			r6 = fma(r16, 0.5, (-0.5))
			r16 = fma(r18, r12, r11)
			r18 = (r27 * 0)
			r27 = A.ScaleAttr[3]
			r11 = fma(K[24], 0, r9)
			r9 = fma(r21, 2.0, 0)
			r21 = fma(K[20], 0, r8)
			r8 = (r23 * 0)
			r23 = (r6 * 0)
			r6 = (r28 * 0)
			r28 = A.ScaleAttr[2]
			r17 = (r11 * r11)
			r11 = (0.0 - r13)
			K[16] = (r19 * r11)
			r11 = fma(r22, r12, r2)
			r2 = fma(r5, r12, r7)
			r7 = (r9 * r8)
			r12 = fma(r21, r21, r17)
			r21 = fma(r23, 2.0, 0)
			r23 = (r6 * r4)
			r17 = (r8 * r10)
			r8 = (r18 * r15)
			r5 = fma(K[16], 0, r19)
			r19 = fma(r26, 2.0, 0)
			r26 = fma(r3, 1, r16)
			r16 = fma(r3, 2.5, r2)
			r2 = fma(r3, 1, r11)
			r11 = fma(r23, (-2.0), r4)
			r4 = fma(r17, (-2.0), r10)
			r10 = fma(r8, (-2.0), r15)
			r15 = fma(r5, r5, r12)
			r5 = (r25 + (-0.5))
			r25 = (r21 * r18)
			r18 = (r24 + (-0.5))
			r24 = (r14 + (-0.5))
			r14 = (r19 * r6)
			r6 = sqrt(r15)
			r15 = fma(r7, (-2.0), r9)
			r7 = fma(r5, 0, r4)
			r4 = fma(r25, (-2.0), r21)
			r25 = fma(r18, 0, r10)
			r18 = fma(r14, (-2.0), r19)
			r14 = fma(r24, 0, r11)
			r11 = (r2 * r27)
			r2 = fma(r15, r1, r7)
			r15 = (r20 * r26)
			r26 = fma(r4, r1, r25)
			r4 = (r16 * r28)
			r16 = fma(r18, r1, r14)
			r18 = (r13 * r6)
			r6 = (r11 * D[3][4])
			r11 = (r15 * D[3][2])
			r15 = sin(r2)
			r13 = cos(r26)
			r14 = cos(r2)
			K[11] = (r6 * r18)
			K[33] = sin(r26)
			K[12] = (r11 * r18)
			r11 = cos(r16)
			r26 = (r4 * D[3][3])
			r4 = sin(r16)
			K[19] = (r26 * r18)
			K[13] = (r13 * r14)
			r26 = (r11 * r14)
			r18 = (r15 * r4)
			K[25] = (r13 * r11)
			r16 = (r15 * r11)
			r11 = (r4 * r14)
			K[23] = fma(K[33], r26, r18)
			r14 = (r15 * r13)
			K[7] = (r13 * r4)
			r4 = (0.0 - r11)
			r13 = fma(K[33], r16, r4)
			K[30] = (0.0 - r14)
			r14 = (0.0 - r16)
			K[8] = fma(K[33], r11, r14)
			r14 = fma(K[33], r18, r26)
			K[10] = (0.0 - r13)
			K[32] = (0.0 - r14)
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.40000000596046448, r6)
			r6 = (K[11] * r7)
			r7 = (K[12] * r8)
			r8 = (0.0 - r6)
			r9 = (K[33] * r8)
			r8 = (K[19] * r5)
			r5 = fma(r7, K[13], r9)
			r9 = (r6 * K[25])
			r10 = fma(r7, K[23], r9)
			r9 = fma(r8, K[30], r5)
			r5 = (r6 * K[7])
			r11 = fma(r8, K[10], r10)
			r10 = (0.0 + r9)
			r9 = fma(r7, K[8], r5)
			r5 = (0.0 * r6)
			r6 = (0.0 + r11)
			r11 = (r10 * K[18])
			r12 = fma(r8, K[32], r9)
			r9 = fma(0.0, r7, r5)
			r5 = (r10 * K[9])
			r7 = (r10 * K[17])
			r10 = fma(r6, K[21], r11)
			r11 = (0.0 + r12)
			r12 = (0.0 - r8)
			r8 = fma(0.0, r12, r9)
			r12 = fma(r6, K[14], r5)
			r5 = fma(r11, K[15], r10)
			r10 = (r8 + 1.0)
			r8 = fma(r6, K[31], r7)
			r7 = fma(r11, K[29], r12)
			r12 = fma(K[28], r10, r5)
			r5 = fma(r11, K[27], r8)
			r11 = fma(K[26], r10, r7)
			r7 = fma(K[24], 0, r12)
			r12 = fma(K[22], r10, r5)
			r5 = fma(K[20], 0, r11)
			r11 = (r7 * W[11][1])
			r10 = (r7 * W[9][1])
			r8 = (r7 * W[8][1])
			r6 = (r7 * W[10][1])
			r7 = fma(K[16], 0, r12)
			r12 = fma(r5, W[11][2], r11)
			r11 = fma(r5, W[9][2], r10)
			r10 = fma(r5, W[8][2], r8)
			r8 = fma(r5, W[10][2], r6)
			r5 = fma(r7, W[11][3], r12)
			r12 = fma(r7, W[9][3], r11)
			r11 = fma(r7, W[8][3], r10)
			r10 = fma(r7, W[10][3], r8)
			r8 = (r5 + W[11][4])
			r5 = (r12 + W[9][4])
			r12 = (r11 + W[8][4])
			r11 = (r10 + W[10][4])
			r4 = r12
			r3 = r5
			r1 = r11
			r2 = r8
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

