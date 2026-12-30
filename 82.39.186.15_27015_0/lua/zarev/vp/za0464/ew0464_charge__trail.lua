-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_charge__trail.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47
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
			r2 = A.EmtMat0Attr[2]
			r3 = A.EmtMat1Attr[2]
			r4 = A.EmtMat2Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[3]
			r7 = A.EmtMat2Attr[3]
			r8 = A.RandomAttr[2]
			r9 = (r2 * r2)
			r10 = A.EmtMat2Attr[1]
			r11 = A.RandomAttr[3]
			r12 = A.EmtMat0Attr[1]
			r13 = fma(r3, r3, r9)
			r9 = (r5 * r5)
			r14 = (r1 + D[2][4])
			r15 = fma(r4, r4, r13)
			r13 = A.RandomAttr[1]
			r16 = fma(r6, r6, r9)
			r9 = sqrt(r15)
			r17 = fma(r7, r7, r16)
			r16 = sqrt(r17)
			r18 = (r11 * 2.0)
			r19 = (r8 + r11)
			r20 = floor(r18)
			r18 = (r9 > 0.0)
			r9 = A.ScaleAttr[1]
			r21 = A.ScaleAttr[2]
			r22 = A.ScaleAttr[3]
			r23 = (r1 < 0.0010000000474974513)
			r24 = fma(r19, 0.5, (-0.5))
			r19 = (r1 * r1)
			r25 = mn(0.0, r13)
			r26 = (r13 * 2.0)
			r27 = (r16 > 0.0)
			r16 = floor(r26)
			r26 = (r8 * 2.0)
			r28 = A.EmtMat1Attr[1]
			r29 = (r25 + (-0.0))
			r25 = clamp(r29, 0.0, 1.0)
			r29 = floor(r26)
			r26 = (r13 + r8)
			r30 = A.LocalVecAttr[1]
			r31 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r33 = (r13 + r11)
			r34 = (r25 + r9)
			r25 = r28
			r9 = (r14 * r14)
			r35 = (r19 * 0)
			r19 = fma(r26, 0.5, (-0.5))
			r26 = fma(r33, 0.5, (-0.5))
			r33 = (r29 < 0.0)
			r36 = (r33 and 1.0 or 0.0)
			r33 = (r29 > 0.0)
			r29 = (r33 and 1.0 or 0.0)
			r33 = (r21 * 1)
			r21 = (r20 < 0.0)
			r37 = (r21 and 1.0 or 0.0)
			r21 = (r20 > 0.0)
			r20 = (r21 and 1.0 or 0.0)
			r21 = (r9 * 0)
			r9 = (r16 < 0.0)
			r38 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r36)
			r36 = (r9 + r29)
			r9 = (r16 > 0.0)
			r16 = (r9 and 1.0 or 0.0)
			r9 = (r22 * 1)
			r22 = (0.0 - r37)
			r37 = (r22 + r20)
			r20 = r9
			r22 = (r21 * 0.5)
			r29 = (r22 * (-1))
			r22 = (r21 * 0.5)
			r39 = (r22 * 0)
			r22 = (r21 * 0.5)
			r21 = (r22 * 0)
			r22 = (0.0 - r38)
			r38 = (r22 + r16)
			r22 = fma(r14, r30, r21)
			r21 = fma(r14, r31, r29)
			r29 = fma(r14, r32, r39)
			r14 = (r35 * 0.5)
			r39 = (r14 * (-1))
			r14 = (r35 * 0.5)
			r16 = (r14 * 0)
			r14 = (r35 * 0.5)
			r35 = (r14 * 0)
			r14 = fma(r1, r31, r39)
			r39 = (r1 * (-0.029146317580716615))
			r40 = fma(r1, r32, r16)
			r16 = fma(r1, r30, r35)
			r1 = r16
			r16 = r14
			r14 = r40
			if r23 then
				r23 = (r30 * r30)
				r40 = fma(r31, r31, r23)
				r23 = fma(r32, r32, r40)
				r40 = rsq(r23)
				r23 = (r40 * r30)
				r30 = (r40 * r31)
				r31 = (r40 * r32)
				r40 = fma(r23, (-0.0010000000474974513), r22)
				r23 = fma(r30, (-0.0010000000474974513), r21)
				r30 = fma(r31, (-0.0010000000474974513), r29)
				r1 = r40
				r16 = r23
				r14 = r30
			end
			r30 = (0.0 - r1)
			r1 = (r22 + r30)
			r30 = (r19 * 0)
			r19 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r40 = A.InitRotateAttr[3]
			r31 = (0.0 - r16)
			r16 = (r21 + r31)
			r31 = (0.0 - r14)
			r14 = (r29 + r31)
			r31 = exp2(r39)
			r39 = (r1 * r12)
			r32 = (r1 * r28)
			r35 = (r1 * r10)
			r1 = (r24 * 0)
			r24 = (r26 * 0)
			r26 = fma(r16, r2, r39)
			r39 = fma(r16, r3, r32)
			r32 = fma(r16, r4, r35)
			r16 = A.ScaleAttr[4]
			r35 = (r37 * 0)
			r37 = fma(r1, 2.0, 0)
			r1 = fma(r14, r5, r26)
			r26 = fma(r14, r6, r39)
			r39 = fma(r14, r7, r32)
			r14 = fma(r30, 2.0, 0)
			r30 = fma(r24, 2.0, 0)
			r24 = (r36 * 0)
			r36 = (0.0 + r1)
			r1 = (r38 * 0)
			r38 = (0.0 + r26)
			r26 = (0.0 + r39)
			r32 = r39
			r39 = r14
			r41 = r36
			r42 = r38
			r43 = r26
			if r18 then
				r44 = rsq(r15)
				r32 = r44
			end
			r44 = (r37 * r35)
			r15 = (r35 * r23)
			r35 = (r36 * r36)
			r36 = (r1 * r40)
			r45 = (r24 * r19)
			r46 = r32
			r47 = fma(r31, (-50.000047683761295), 50.000047683761295)
			r31 = fma(r44, (-2.0), r37)
			r37 = fma(r15, (-2.0), r23)
			r15 = fma(r38, r38, r35)
			r35 = A.LocalPosAttr[1]
			r38 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r44 = (r8 + (-0.5))
			r8 = fma(r36, (-2.0), r40)
			r40 = (r14 * r24)
			r24 = fma(r45, (-2.0), r19)
			r19 = (r13 + (-0.5))
			r13 = fma(r26, r26, r15)
			r15 = (r30 * r1)
			r1 = sqrt(r13)
			r13 = (r11 + (-0.5))
			r11 = fma(r44, 6.2831854820251465, r37)
			K[16] = (r9 * D[3][4])
			r9 = fma(r40, (-2.0), r14)
			if r27 then
				r40 = rsq(r17)
				r39 = r40
			end
			r40 = r39
			r17 = fma(r19, 0, r24)
			r24 = fma(r15, (-2.0), r30)
			r15 = fma(r13, 0.087266460061073303, r8)
			r13 = r17
			if r18 then
				r8 = (r32 * r3)
				r20 = r8
			end
			r8 = fma(r31, r47, r11)
			r11 = fma(r9, r47, r17)
			r9 = r20
			if r18 then
				r20 = (r32 * r4)
				r13 = r20
			end
			r20 = (r1 < 0.0010000000474974513)
			r1 = fma(r24, r47, r15)
			r47 = fma(r22, r16, r35)
			r35 = fma(r21, r16, r38)
			r38 = fma(r29, r16, r23)
			r16 = r13
			if (not r18) then
				r16 = 0
			end
			r13 = r16
			if (not r18) then
				r9 = 0
			end
			r23 = r9
			if r20 then
				r20 = (r22 * r10)
				r15 = (r22 * r28)
				r24 = (r22 * r12)
				r22 = fma(r21, r4, r20)
				r20 = fma(r21, r3, r15)
				r15 = fma(r21, r2, r24)
				r21 = fma(r29, r7, r22)
				r22 = fma(r29, r6, r20)
				r20 = fma(r29, r5, r15)
				r29 = (0.0 + r21)
				r21 = (0.0 + r22)
				r22 = (0.0 + r20)
				r41 = r22
				r42 = r21
				r43 = r29
			end
			r29 = (r41 * r41)
			r21 = A.EmtMat0Attr[4]
			r22 = (r47 * r10)
			r10 = (r16 * r42)
			r20 = (r43 * r9)
			r15 = (r47 * r28)
			r28 = (r47 * r12)
			r12 = A.EmtMat1Attr[4]
			r47 = fma(r42, r42, r29)
			r29 = fma(r35, r4, r22)
			r22 = r10
			if r18 then
				r4 = (r32 * r2)
				r46 = r4
			end
			r4 = (r20 == r10)
			r20 = A.EmtMat2Attr[4]
			r10 = r46
			if (not r18) then
				r10 = 0
			end
			if r27 then
				r18 = (r39 * r7)
				r22 = r18
			end
			r18 = fma(r43, r43, r47)
			r47 = r22
			if (not r27) then
				r47 = 0
			end
			r22 = rsq(r18)
			if r27 then
				r18 = (r39 * r5)
				r25 = r18
			end
			r18 = fma(r35, r3, r15)
			r3 = fma(r35, r2, r28)
			r28 = r25
			if (not r27) then
				r28 = 0
			end
			r25 = r10
			if r27 then
				r2 = (r39 * r6)
				r40 = r2
			end
			r2 = r40
			if (not r27) then
				r2 = 0
			end
			if r4 then
				r27 = fma(r47, 0.0010000000474974513, r16)
				r13 = r27
			end
			r27 = fma(r38, r5, r3)
			r3 = fma(r38, r6, r18)
			if r4 then
				r18 = fma(r28, 0.0010000000474974513, r10)
				r25 = r18
			end
			r18 = fma(r38, r7, r29)
			r7 = (r22 * r42)
			r42 = (r22 * r43)
			if r4 then
				r4 = fma(r2, 0.0010000000474974513, r9)
				r23 = r4
			end
			r4 = (r22 * r41)
			K[19] = (r27 + r21)
			K[11] = (r3 + r12)
			r12 = (0.0 - r13)
			r3 = (r7 * r12)
			r12 = (0.0 - r25)
			r21 = (r42 * r12)
			r12 = (r34 * 1)
			r34 = (0.0 - W[17][1])
			r27 = (K[19] + r34)
			r34 = (0.0 - r23)
			r41 = (0.0 - r3)
			r3 = fma(r42, r34, r41)
			r41 = cos(r1)
			r34 = (0.0 - r23)
			r23 = (r4 * r34)
			r34 = sin(r1)
			r1 = (0.0 - r13)
			r13 = (0.0 - r21)
			r21 = fma(r4, r1, r13)
			r1 = cos(r8)
			r13 = (0.0 - W[17][2])
			r22 = (K[11] + r13)
			r13 = sin(r8)
			r8 = (r27 * r27)
			r27 = sin(r11)
			r9 = (r3 * r3)
			r2 = cos(r11)
			r11 = (0.0 - r25)
			r25 = (0.0 - r23)
			r23 = fma(r7, r11, r25)
			K[18] = (r12 * D[3][2])
			r12 = fma(r22, r22, r8)
			r22 = fma(r21, r21, r9)
			K[22] = (r18 + r20)
			r20 = (r1 * r41)
			r18 = (r13 * r41)
			r9 = fma(r23, r23, r22)
			r22 = (r1 * r27)
			r8 = rsq(r9)
			r9 = (r1 * r2)
			r1 = (r13 * r2)
			r11 = (r27 * r13)
			r13 = (r2 * r41)
			r2 = (0.0 - W[17][3])
			r25 = (K[22] + r2)
			r2 = (r27 * r41)
			r27 = (0.0 - r1)
			r41 = fma(r34, r22, r27)
			r27 = (0.0 - r22)
			r22 = fma(r34, r1, r27)
			r27 = fma(r34, r9, r11)
			r1 = (r13 * r4)
			r43 = fma(r34, r11, r9)
			r9 = (r3 * r8)
			r3 = (r23 * r8)
			r23 = fma(r25, r25, r12)
			r25 = (r21 * r8)
			r8 = sqrt(r23)
			r23 = (r13 * r7)
			r21 = (r27 * r7)
			r12 = (0.0 - r9)
			r11 = fma(r34, r12, r1)
			r1 = (r7 * r3)
			r12 = (r13 * r42)
			r13 = (r27 * r4)
			r29 = (0.0 - r25)
			r38 = fma(r34, r29, r23)
			r23 = fma(r20, r25, r21)
			r21 = (r22 * r7)
			r29 = (r27 * r42)
			r27 = (r22 * r42)
			r10 = (0.0 - r1)
			r1 = fma(r42, r25, r10)
			r10 = (r42 * r9)
			K[15] = (r33 * D[3][3])
			r33 = (0.0 - r3)
			r42 = fma(r34, r33, r12)
			r34 = fma(r20, r9, r13)
			r13 = fma(r18, r25, r21)
			r21 = (r22 * r4)
			r22 = (r4 * r25)
			r25 = (0.0 - r10)
			r10 = fma(r4, r3, r25)
			K[8] = fma(r2, r1, r11)
			r11 = fma(r18, r3, r27)
			r27 = fma(r18, r9, r21)
			r18 = (0.0 - r22)
			r22 = fma(r7, r9, r18)
			K[9] = fma(r41, r1, r34)
			K[10] = fma(r2, r10, r38)
			r38 = fma(r20, r3, r29)
			K[12] = fma(r2, r22, r42)
			K[7] = fma(r43, r1, r27)
			K[13] = fma(r41, r10, r23)
			K[14] = fma(r41, r22, r38)
			r41 = mn(r8, 3)
			K[21] = fma(r43, r10, r13)
			K[17] = fma(r43, r22, r11)
			K[20] = (r41 * 0.33333333333333331)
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
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r7)
			r7 = (K[18] * r6)
			r6 = (K[15] * r8)
			r8 = (r6 * K[8])
			r9 = (r6 * K[10])
			r10 = fma(r7, K[9], r8)
			r8 = (r6 * K[12])
			r6 = fma(r7, K[13], r9)
			r9 = fma(r5, K[7], r10)
			r10 = fma(r7, K[14], r8)
			r8 = fma(r5, K[21], r6)
			r6 = (0.0 + r9)
			r9 = fma(r5, K[17], r10)
			r5 = (0.0 + r8)
			r8 = fma(K[20], r6, K[19])
			r6 = (0.0 + r9)
			r9 = fma(K[20], r5, K[11])
			r5 = (r8 * W[0][1])
			r10 = (r8 * W[2][1])
			r7 = fma(K[20], r6, K[22])
			r6 = (r8 * W[1][1])
			r11 = fma(r9, W[0][2], r5)
			r5 = fma(r9, W[2][2], r10)
			r10 = (r8 * W[3][1])
			r12 = (r8 * W[11][1])
			r13 = (r8 * W[9][1])
			r14 = fma(r9, W[1][2], r6)
			r6 = fma(r7, W[0][3], r11)
			r11 = fma(r7, W[2][3], r5)
			r5 = (r8 * W[8][1])
			r8 = fma(r9, W[11][2], r12)
			r12 = fma(r9, W[9][2], r13)
			r13 = fma(r7, W[1][3], r14)
			r14 = (r6 + W[0][4])
			r6 = fma(r9, W[3][2], r10)
			r10 = (r11 + W[2][4])
			r11 = fma(r9, W[8][2], r5)
			r9 = fma(r7, W[11][3], r8)
			r8 = (r13 + W[1][4])
			r13 = (r14 * W[7][1])
			r5 = fma(r7, W[3][3], r6)
			r6 = (r10 + 0)
			r10 = (r14 * W[6][1])
			r14 = fma(r7, W[9][3], r12)
			r12 = fma(r7, W[8][3], r11)
			r11 = fma(r8, W[7][2], r13)
			r13 = (r5 + W[3][4])
			r5 = (r9 + W[11][4])
			r9 = fma(r8, W[6][2], r10)
			r8 = (r14 + W[9][4])
			r14 = (r12 + W[8][4])
			r12 = fma(r6, W[7][3], r11)
			r2 = r14
			r4 = r8
			r8 = fma(r6, W[6][3], r9)
			r9 = fma(r13, W[7][4], r12)
			r12 = fma(r13, W[6][4], r8)
			r13 = (1.0 / r9)
			r9 = (r12 * r13)
			r12 = (r5 * r9)
			r1 = r12
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

