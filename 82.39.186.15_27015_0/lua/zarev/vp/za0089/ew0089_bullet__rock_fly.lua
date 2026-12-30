-- oink.industries
-- lua source: lua/zarev/vp/za0089/ew0089_bullet__rock_fly.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[2]
			r3 = A.RandomAttr[3]
			r4 = A.RandomAttr[1]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = A.EmtMat0Attr[1]
			r9 = A.EmtMat0Attr[2]
			r10 = A.EmtMat0Attr[3]
			r11 = A.EmtMat1Attr[1]
			r12 = A.EmtMat1Attr[2]
			r13 = A.EmtMat1Attr[3]
			r14 = (r2 * 2.0)
			r15 = floor(r14)
			r14 = (r2 + r3)
			r16 = (r4 + r3)
			r17 = (r4 + r2)
			r18 = (r3 * 2.0)
			r19 = floor(r18)
			r18 = A.EmtMat2Attr[1]
			r20 = A.EmtMat2Attr[2]
			r21 = A.EmtMat2Attr[3]
			r22 = fma(r14, 0.5, (-0.5))
			r14 = fma(r16, 0.5, (-0.5))
			r16 = (r6 * 1)
			r6 = (r9 * r9)
			r23 = (r8 * r8)
			r24 = (r10 * r10)
			r25 = (r4 * 2.0)
			r26 = fma(r17, 0.5, (-0.5))
			r17 = floor(r25)
			r25 = fma(r12, r12, r6)
			r6 = fma(r11, r11, r23)
			r23 = fma(r13, r13, r24)
			r24 = mn(0.0, r4)
			r27 = (r7 * 1)
			r7 = (r19 < 0.0)
			r28 = (r7 and 1.0 or 0.0)
			K[27] = (r16 * D[3][3])
			r16 = (r24 + (-0.0))
			r24 = clamp(r16, 0.0, 1.0)
			K[17] = (r27 * D[3][4])
			r27 = (r19 > 0.0)
			r19 = (r27 and 1.0 or 0.0)
			r27 = fma(r20, r20, r25)
			r25 = fma(r18, r18, r6)
			r6 = fma(r21, r21, r23)
			r23 = sqrt(r27)
			r16 = (r24 + r5)
			r5 = sqrt(r25)
			r24 = (r15 < 0.0)
			r7 = (r24 and 1.0 or 0.0)
			r24 = (r15 > 0.0)
			r15 = (r24 and 1.0 or 0.0)
			r24 = sqrt(r6)
			r29 = (0.0 - r28)
			r28 = (r29 + r19)
			r19 = (r17 < 0.0)
			r29 = (r19 and 1.0 or 0.0)
			r19 = (r17 > 0.0)
			r17 = (r19 and 1.0 or 0.0)
			r19 = (r16 * 1)
			r16 = (0.0 - r7)
			r7 = (r16 + r15)
			r16 = (r22 * 0)
			r22 = (r14 * 0.27925267815589905)
			r14 = (r23 > 0.0)
			r23 = (0.0 - r29)
			r29 = (r23 + r17)
			r17 = (r5 > 0.0)
			r5 = r6
			r23 = r18
			r15 = r8
			r30 = r10
			r31 = (r26 * 0)
			r26 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = (r7 * 0)
			r7 = (r24 > 0.0)
			r24 = A.ScaleAttr[4]
			r35 = fma(r31, 2.0, 0)
			K[9] = (r19 * D[3][2])
			r19 = fma(r16, 2.0, 0)
			r16 = fma(r22, 2.0, 0)
			r22 = (r35 * r34)
			r31 = (r28 * 0)
			r28 = A.LocalVecAttr[1]
			r36 = A.LocalVecAttr[2]
			r37 = A.LocalVecAttr[3]
			r38 = (r29 * 0)
			r29 = A.LocalPosAttr[1]
			r39 = A.LocalPosAttr[2]
			r40 = A.LocalPosAttr[3]
			r41 = fma(r22, (-2.0), r35)
			r22 = (r1 + D[2][4])
			r35 = (r34 * r26)
			r34 = (r19 * r31)
			r42 = (r16 * r38)
			r43 = (r31 * r32)
			r31 = (r38 * r33)
			r38 = r29
			r44 = r36
			r45 = r37
			r46 = fma(r34, (-2.0), r19)
			r34 = fma(r42, (-2.0), r16)
			r42 = fma(r43, (-2.0), r32)
			r43 = fma(r31, (-2.0), r33)
			r33 = fma(r35, (-2.0), r26)
			r26 = (r4 + (-0.5))
			r4 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r2 = r26
			r35 = (r22 * (-0.036525840746621956))
			r31 = exp2(r35)
			r35 = fma((-39.49792778235846), r31, 39.49792778235846)
			r31 = (0.0 - r35)
			r35 = (r22 + r31)
			r31 = (r35 * 40.000038147009036)
			r35 = (r31 * 0.0044999998062849045)
			r31 = (r35 * 0)
			r32 = (r35 * (-1))
			r16 = (r35 * 0)
			r35 = (r22 * (-0.036525840746621956))
			r22 = exp2(r35)
			r35 = fma(r22, (-40.000038147009036), 40.000038147009036)
			r22 = fma(r26, 0, r33)
			if r17 then
				r26 = rsq(r25)
				r2 = r26
			end
			r26 = fma(r3, 0, r42)
			if r7 then
				r3 = rsq(r6)
				r5 = r3
			end
			r3 = fma(r35, r28, r31)
			r28 = A.EmtMat0Attr[4]
			r31 = fma(r4, 6.2831840515136719, r43)
			r4 = fma(r35, r36, r32)
			r36 = fma(r35, r37, r16)
			r37 = fma(r41, r1, r22)
			r22 = fma(r46, r1, r26)
			r26 = fma(r3, r24, r29)
			r29 = r4
			r3 = r26
			r46 = r5
			if r14 then
				r41 = rsq(r27)
				r38 = r41
			end
			r41 = fma(r34, r1, r31)
			r1 = fma(r4, r24, r39)
			r4 = fma(r36, r24, r40)
			r36 = r38
			if (not r17) then
				r44 = 0
			end
			r24 = (r26 * r18)
			r40 = sin(r22)
			r39 = cos(r22)
			K[11] = r44
			if r17 then
				r44 = (r2 * r11)
				K[11] = r44
			end
			r44 = cos(r41)
			r22 = (r26 * r11)
			r11 = cos(r37)
			r34 = fma(r1, r20, r24)
			r24 = sin(r37)
			if r14 then
				r37 = (r38 * r20)
				r45 = r37
			end
			K[25] = sin(r41)
			r41 = (r26 * r8)
			K[21] = r45
			if r17 then
				r45 = (r2 * r18)
				r29 = r45
			end
			K[23] = r29
			if r17 then
				r29 = (r2 * r8)
				r23 = r29
			end
			r29 = fma(r1, r12, r22)
			K[12] = r23
			if r14 then
				r23 = (r38 * r12)
				r15 = r23
			end
			K[28] = r15
			if r14 then
				r15 = (r38 * r9)
				r36 = r15
			end
			r15 = fma(r1, r9, r41)
			r41 = (r44 * r40)
			K[20] = r36
			if r7 then
				r36 = (r5 * r13)
				r3 = r36
			end
			r36 = fma(r4, r13, r29)
			r29 = (r11 * r40)
			K[29] = (r44 * r11)
			r13 = (r11 * r39)
			r11 = (r24 * r39)
			K[26] = (r44 * r24)
			r1 = (r24 * r40)
			K[24] = (r44 * r39)
			K[8] = fma(K[25], r13, r1)
			r44 = (0.0 - r29)
			K[7] = fma(K[25], r11, r44)
			r44 = (0.0 - r11)
			r11 = fma(K[25], r29, r44)
			r44 = fma(r4, r10, r15)
			r15 = fma(K[25], r1, r13)
			r1 = A.EmtMat2Attr[4]
			K[10] = (0.0 - r41)
			K[22] = (r44 + r28)
			r28 = A.EmtMat1Attr[4]
			K[18] = r3
			if (not r17) then
				K[12] = 0
			end
			K[16] = (0.0 - r11)
			K[15] = (0.0 - r15)
			if (not r14) then
				K[20] = 0
			end
			if (not r17) then
				K[23] = 0
			end
			if (not r14) then
				K[28] = 0
			end
			if r7 then
				r17 = (r5 * r10)
				r30 = r17
			end
			K[30] = r30
			if (not r7) then
				K[30] = 0
			end
			if (not r14) then
				K[21] = 0
			end
			if (not r7) then
				K[18] = 0
			end
			if r7 then
				r14 = (r5 * r21)
				r46 = r14
			end
			r14 = fma(r4, r21, r34)
			K[19] = r46
			if (not r7) then
				K[19] = 0
			end
			K[13] = (r36 + r28)
			K[14] = (r14 + r1)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[17] * r7)
			r7 = (K[27] * r8)
			r8 = (K[9] * r6)
			r6 = (0.0 - r5)
			r9 = (K[25] * r6)
			r6 = (0.0 * r5)
			r10 = (K[29] * r5)
			r11 = (K[26] * r5)
			r5 = fma(r8, K[24], r9)
			r9 = fma(0.0, r8, r6)
			r6 = fma(r8, K[8], r10)
			r10 = fma(r7, K[10], r5)
			r5 = fma(r8, K[7], r11)
			r8 = fma(r7, K[16], r6)
			r6 = (0.0 + r10)
			r10 = fma(r7, K[15], r5)
			r5 = (0.0 - r7)
			r7 = fma(0.0, r5, r9)
			r9 = (0.0 + r8)
			r8 = (r6 * K[12])
			r5 = (0.0 + r10)
			r10 = (r6 * K[11])
			r11 = fma(r9, K[20], r8)
			r8 = (r6 * K[23])
			r6 = fma(r9, K[28], r10)
			r10 = (r7 + 1.0)
			r7 = fma(r5, K[30], r11)
			r11 = fma(r9, K[21], r8)
			r8 = fma(r5, K[18], r6)
			r6 = fma(K[22], r10, r7)
			r7 = fma(r5, K[19], r11)
			r11 = fma(K[13], r10, r8)
			r8 = (r6 * W[0][1])
			r5 = (r6 * W[1][1])
			r9 = (r6 * W[2][1])
			r12 = fma(K[14], r10, r7)
			r7 = fma(r11, W[0][2], r8)
			r8 = fma(r11, W[1][2], r5)
			r5 = fma(r11, W[2][2], r9)
			r9 = (r6 * W[3][1])
			r10 = fma(r12, W[0][3], r7)
			r7 = fma(r12, W[1][3], r8)
			r8 = fma(r12, W[2][3], r5)
			r5 = (r10 + W[0][4])
			r10 = fma(r11, W[3][2], r9)
			r9 = (r7 + W[1][4])
			r7 = (r8 + W[2][4])
			r8 = (r5 * W[7][1])
			r13 = fma(r12, W[3][3], r10)
			r10 = (r5 * W[6][1])
			r5 = (r7 + 0)
			r7 = (r6 * W[11][1])
			r14 = fma(r9, W[7][2], r8)
			r8 = (r13 + W[3][4])
			r13 = fma(r9, W[6][2], r10)
			r10 = (r6 * W[9][1])
			r9 = fma(r5, W[7][3], r14)
			r14 = (r6 * W[8][1])
			r6 = fma(r5, W[6][3], r13)
			r5 = fma(r11, W[11][2], r7)
			r7 = fma(r8, W[7][4], r9)
			r9 = fma(r11, W[9][2], r10)
			r10 = (1.0 / r7)
			r7 = fma(r11, W[8][2], r14)
			r11 = fma(r8, W[6][4], r6)
			r8 = fma(r12, W[11][3], r5)
			r5 = fma(r12, W[9][3], r9)
			r9 = fma(r12, W[8][3], r7)
			r12 = (r8 + W[11][4])
			r8 = (r11 * r10)
			r11 = (r5 + W[9][4])
			r5 = (r9 + W[8][4])
			r9 = (r8 * r12)
			r3 = r5
			r4 = r11
			r1 = r9
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

