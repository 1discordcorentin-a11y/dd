-- oink.industries
-- lua source: lua/zarev/vp/za0425/ew0425_warp_main__ground.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51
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
			r12 = (r4 * r4)
			r13 = (r2 * r2)
			r14 = (r5 * r5)
			r15 = fma(r6, r6, r12)
			r12 = fma(r7, r7, r13)
			r13 = A.RandomAttr[1]
			r16 = fma(r8, r8, r14)
			r14 = fma(r9, r9, r15)
			r15 = fma(r10, r10, r12)
			r12 = sqrt(r14)
			r17 = fma(r11, r11, r16)
			r16 = sqrt(r15)
			r18 = sqrt(r17)
			r19 = (r12 > 0.0)
			r12 = A.ScaleAttr[1]
			r20 = (r16 > 0.0)
			r16 = (r18 > 0.0)
			r21 = mn(0.0, r13)
			r22 = r14
			r23 = r18
			if r19 then
				r18 = rsq(r14)
				r22 = r18
			end
			if r20 then
				r18 = rsq(r15)
				r15 = r18
			else
				r15 = 0
			end
			r18 = r15
			if r16 then
				r15 = rsq(r17)
				r17 = r15
			else
				r17 = 0
			end
			r15 = r17
			if (not r19) then
				r23 = 0
			end
			r17 = (r21 + (-0.0))
			r21 = clamp(r17, 0.0, 1.0)
			K[15] = r23
			if (not r20) then
				r18 = 0
			end
			K[30] = r18
			if (not r16) then
				r15 = 0
			end
			K[28] = r15
			r23 = (r21 + r12)
			if r19 then
				r21 = (r22 * r4)
				K[15] = r21
			end
			if r19 then
				r21 = (r22 * r6)
				K[17] = r21
			else
				K[17] = 0
			end
			if r20 then
				r21 = (r18 * r2)
				K[26] = r21
			else
				K[26] = 0
			end
			if r20 then
				r21 = (r18 * r7)
				K[27] = r21
			else
				K[27] = 0
			end
			if r16 then
				r21 = (r15 * r5)
				r12 = r21
			else
				r12 = 0
			end
			K[24] = r12
			if r16 then
				r12 = (r15 * r8)
				K[23] = r12
			else
				K[23] = 0
			end
			if r19 then
				r19 = (r22 * r9)
				K[13] = r19
			else
				K[13] = 0
			end
			if r20 then
				r20 = (r18 * r10)
				K[30] = r20
			end
			if r16 then
				r20 = (r15 * r11)
				K[28] = r20
			end
			if (not r16) then
				K[24] = 0
			end
			r16 = (1.0 / r3)
			r3 = (r1 * r16)
			r16 = A.RandomAttr[2]
			r20 = A.RandomAttr[3]
			r15 = (r13 + r16)
			r18 = (r16 + r20)
			r19 = (r13 + r20)
			r22 = fma(r15, 0.5, (-0.5))
			r15 = fma(r18, 0.5, (-0.5))
			r18 = fma(r19, 0.5, (-0.5))
			r19 = (r13 * 2.0)
			r12 = floor(r19)
			r19 = (r3 + (-0.15000000596046448))
			r21 = (r12 < 0.0)
			r17 = (r21 and 1.0 or 0.0)
			r21 = (r12 > 0.0)
			r12 = (r21 and 1.0 or 0.0)
			r21 = (r3 + (-0.31999999284744263))
			r14 = (r3 + (-0.54000002145767212))
			r24 = (0.0 - r17)
			r17 = (r24 + r12)
			r12 = (r3 + (-0.070000000298023224))
			r24 = fma(1.0454544961945149, r21, 1.2999999523162842)
			r25 = fma(1.0454544961945149, r21, 1.2999999523162842)
			r26 = fma(1.0454544961945149, r21, 1.2999999523162842)
			r21 = (r16 * 2.0)
			r27 = (r3 + 0)
			r28 = floor(r21)
			r21 = fma((-0.92000007629394531), r14, 1.5299999713897705)
			r29 = fma((-0.92000007629394531), r14, 1.5299999713897705)
			r30 = fma((-0.92000007629394531), r14, 1.5299999713897705)
			r14 = (r20 * 2.0)
			r31 = fma(1.4117648708779222, r19, 1.059999942779541)
			r32 = floor(r14)
			r14 = fma(1.4117648708779222, r19, 1.059999942779541)
			r33 = fma(1.4117648708779222, r19, 1.059999942779541)
			r19 = (r3 + (-0.79000002145767212))
			r34 = fma(3.9999988824129895, r12, 0.74000000953674316)
			r35 = fma(3.9999988824129895, r12, 0.74000000953674316)
			r36 = fma(3.9999988824129895, r12, 0.74000000953674316)
			r12 = fma(r27, 4.4285714437766952, 0.43000000715255737)
			r37 = (r28 < 0.0)
			r38 = (r37 and 1.0 or 0.0)
			r37 = fma(r27, 4.4285714437766952, 0.43000000715255737)
			r39 = (r28 > 0.0)
			r28 = (r39 and 1.0 or 0.0)
			r39 = fma(r27, 4.4285714437766952, 0.43000000715255737)
			r27 = (r3 >= 0)
			r40 = (r27 and 1.0 or 0.0)
			r27 = fma((-4.142857305046669), r19, 1.2999999523162842)
			r41 = (r3 >= 0.070000000298023224)
			r42 = (r41 and 1.0 or 0.0)
			r41 = fma((-4.142857305046669), r19, 1.2999999523162842)
			r43 = fma((-4.142857305046669), r19, 1.2999999523162842)
			r19 = (0.0 - r38)
			r38 = (r19 + r28)
			r28 = fma(r40, (-0.43000000715255737), 0.43000000715255737)
			r19 = fma(r40, (-0.43000000715255737), 0.43000000715255737)
			r44 = fma(r40, (-0.43000000715255737), 0.43000000715255737)
			r45 = (r3 >= 0.15000000596046448)
			r46 = (r45 and 1.0 or 0.0)
			r45 = (0.0 - r42)
			r47 = fma(r40, r45, r40)
			r45 = (r1 * (-1/0))
			r40 = (r15 * 0)
			r15 = (r32 < 0.0)
			r48 = (r15 and 1.0 or 0.0)
			r15 = (r18 * 0)
			r18 = (r32 > 0.0)
			r32 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r46)
			r49 = fma(r42, r18, r42)
			r18 = A.InitRotateAttr[1]
			r42 = A.InitRotateAttr[2]
			r50 = A.InitRotateAttr[3]
			r51 = fma(r12, r47, r28)
			r28 = (0.0 - r48)
			r48 = (r28 + r32)
			r28 = exp2(r45)
			r45 = fma(r37, r47, r19)
			r37 = (r22 * 0)
			r22 = fma(r39, r47, r44)
			r39 = (r3 >= 0.31999999284744263)
			r44 = (r39 and 1.0 or 0.0)
			r39 = (r38 * 0)
			r38 = fma(r15, 2.0, 0)
			r15 = fma(r37, 2.0, 0)
			r37 = fma(r40, 2.0, 0)
			r40 = (r48 * 0)
			r48 = (r17 * 0)
			r17 = fma(r28, (-1), 1)
			r28 = fma(r34, r49, r51)
			r34 = (0.0 - r44)
			r51 = fma(r46, r34, r46)
			r34 = fma(r36, r49, r22)
			r22 = fma(r35, r49, r45)
			r35 = (r15 * r39)
			r45 = (r37 * r40)
			r49 = (r38 * r48)
			r36 = fma(r31, r51, r28)
			r28 = fma(r33, r51, r34)
			r34 = A.ScaleAttr[4]
			r33 = (r40 * r42)
			r40 = fma(r14, r51, r22)
			r14 = A.ScaleAttr[2]
			r51 = fma(r35, (-2.0), r15)
			r15 = fma(r45, (-2.0), r37)
			r37 = A.LocalVecAttr[1]
			r45 = A.LocalVecAttr[2]
			r35 = A.LocalVecAttr[3]
			r22 = fma(r49, (-2.0), r38)
			r38 = A.LocalPosAttr[1]
			r49 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r46 = (r1 + D[2][4])
			r1 = (r3 >= 0.54000002145767212)
			r47 = (r1 and 1.0 or 0.0)
			r1 = (r48 * r50)
			r48 = fma(r33, (-2.0), r42)
			r33 = (r39 * r18)
			r39 = (0.0 - r47)
			r42 = fma(r44, r39, r44)
			r44 = fma(r1, (-2.0), r50)
			r50 = (r3 >= 0.79000002145767212)
			r1 = (r50 and 1.0 or 0.0)
			r50 = fma(r33, (-2.0), r18)
			r18 = (r3 >= 1)
			r3 = (r18 and 1.0 or 0.0)
			r18 = fma(r24, r42, r36)
			r24 = fma(r25, r42, r40)
			r40 = fma(r26, r42, r28)
			r28 = (0.0 - r1)
			r26 = fma(r47, r28, r47)
			r28 = (r13 + (-0.5))
			r13 = (r20 + (-0.5))
			r20 = (r16 + (-0.5))
			r16 = (r46 * (-0.15200313166341733))
			r47 = exp2(r16)
			r16 = fma((-9.4912190572137671), r47, 9.4912190572137671)
			r47 = (0.0 - r16)
			r16 = (r46 + r47)
			r47 = (r16 * 9.9999976158147774)
			r16 = (r47 * 0)
			r47 = (r16 * 0)
			r42 = (r16 * 0.05000000074505806)
			r25 = (r16 * 0)
			r16 = (r46 * (-0.15200313166341733))
			r46 = exp2(r16)
			r16 = fma(r46, (-9.9999976158147774), 9.9999976158147774)
			r46 = fma(r29, r26, r24)
			r29 = (0.0 - r3)
			r24 = fma(r1, r29, r1)
			r29 = fma(r13, 0, r44)
			r13 = fma(r20, 6.2831854820251465, r48)
			r20 = fma(r28, 0, r50)
			r50 = A.ScaleAttr[3]
			r28 = fma(r30, r26, r40)
			r30 = fma(r16, r37, r47)
			r37 = fma(r41, r24, r46)
			r41 = fma(r22, r17, r29)
			r29 = fma(r15, r17, r13)
			r13 = fma(r21, r26, r18)
			r18 = A.EmtMat0Attr[4]
			r26 = fma(r51, r17, r20)
			r51 = fma(r16, r45, r42)
			r42 = fma(r3, 0.43000000715255737, r37)
			r37 = fma(r43, r24, r28)
			r43 = fma(r30, r34, r38)
			r30 = cos(r29)
			r38 = sin(r29)
			r29 = fma(r27, r24, r13)
			r13 = A.EmtMat1Attr[4]
			r24 = (r42 * r14)
			r14 = sin(r41)
			r42 = fma(r3, 0.43000000715255737, r37)
			r37 = cos(r41)
			r41 = fma(r16, r35, r25)
			K[22] = sin(r26)
			r16 = fma(r3, 0.43000000715255737, r29)
			r3 = cos(r26)
			K[18] = (r24 * D[3][3])
			r24 = fma(r51, r34, r49)
			r51 = (r42 * r50)
			r50 = (r43 * r9)
			r9 = fma(r41, r34, r31)
			r31 = (r23 * r16)
			r16 = (r30 * r14)
			r23 = (r38 * r37)
			r41 = (r30 * r37)
			r34 = (r14 * r38)
			K[7] = (r31 * D[3][2])
			r31 = (r43 * r4)
			K[29] = (r51 * D[3][4])
			r51 = (0.0 - r16)
			K[8] = fma(K[22], r23, r51)
			K[10] = (r3 * r37)
			K[9] = fma(K[22], r41, r34)
			K[11] = fma(K[22], r34, r41)
			K[25] = (r3 * r38)
			K[14] = (r3 * r14)
			r14 = fma(r24, r10, r50)
			r50 = (0.0 - r23)
			K[16] = fma(K[22], r16, r50)
			r16 = (r43 * r6)
			K[19] = (r3 * r30)
			r30 = fma(r24, r7, r16)
			r7 = fma(r24, r2, r31)
			r31 = A.EmtMat2Attr[4]
			r24 = fma(r9, r8, r30)
			r30 = fma(r9, r5, r7)
			K[21] = (r30 + r18)
			r18 = fma(r9, r11, r14)
			K[12] = (r24 + r13)
			K[20] = (r18 + r31)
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[18] * r5)
			r5 = (K[7] * r8)
			r8 = (r6 * K[8])
			r9 = (K[29] * r7)
			r7 = (r6 * K[10])
			r10 = fma(r5, K[11], r8)
			r8 = (r6 * K[9])
			r11 = fma(r5, K[14], r7)
			r7 = (0.0 * r6)
			r6 = fma(K[25], r9, r10)
			r10 = fma(r5, K[16], r8)
			r8 = (0.0 - r9)
			r12 = fma(K[22], r8, r11)
			r11 = fma(0.0, r5, r7)
			r5 = (0.0 + r6)
			r6 = fma(K[19], r9, r10)
			r10 = (0.0 + r12)
			r12 = fma(0.0, r9, r11)
			r11 = (r5 * K[15])
			r9 = (0.0 + r6)
			r6 = (r5 * K[17])
			r7 = (r5 * K[13])
			r5 = (r12 + 1.0)
			r12 = fma(r10, K[26], r11)
			r11 = fma(r10, K[27], r6)
			r6 = fma(r10, K[30], r7)
			r10 = fma(r9, K[24], r12)
			r12 = fma(r9, K[23], r11)
			r11 = fma(r9, K[28], r6)
			r9 = fma(K[21], r5, r10)
			r10 = fma(K[12], r5, r12)
			r12 = (r9 * W[0][1])
			r6 = fma(K[20], r5, r11)
			r11 = (r9 * W[1][1])
			r5 = (r9 * W[2][1])
			r7 = fma(r10, W[0][2], r12)
			r12 = fma(r10, W[1][2], r11)
			r11 = fma(r10, W[2][2], r5)
			r5 = fma(r6, W[0][3], r7)
			r7 = (r9 * W[3][1])
			r8 = fma(r6, W[1][3], r12)
			r12 = fma(r6, W[2][3], r11)
			r11 = (r5 + W[0][4])
			r5 = fma(r10, W[3][2], r7)
			r7 = (r8 + W[1][4])
			r8 = (r12 + W[2][4])
			r12 = (r11 * W[7][1])
			r13 = (r11 * W[6][1])
			r11 = fma(r6, W[3][3], r5)
			r5 = (r8 + 0)
			r8 = fma(r7, W[7][2], r12)
			r12 = (r11 + W[3][4])
			r11 = fma(r7, W[6][2], r13)
			r13 = (r9 * W[11][1])
			r7 = fma(r5, W[7][3], r8)
			r8 = (r9 * W[9][1])
			r14 = (r9 * W[8][1])
			r9 = fma(r5, W[6][3], r11)
			r11 = fma(r12, W[7][4], r7)
			r7 = fma(r10, W[11][2], r13)
			r13 = (1.0 / r11)
			r11 = fma(r10, W[9][2], r8)
			r8 = fma(r10, W[8][2], r14)
			r10 = fma(r12, W[6][4], r9)
			r12 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[9][3], r11)
			r11 = fma(r6, W[8][3], r8)
			r6 = (r10 * r13)
			r13 = (r12 + W[11][4])
			r12 = (r7 + W[9][4])
			r7 = (r11 + W[8][4])
			r11 = (r6 * r13)
			r2 = r7
			r4 = r12
			r1 = r11
			r3 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

