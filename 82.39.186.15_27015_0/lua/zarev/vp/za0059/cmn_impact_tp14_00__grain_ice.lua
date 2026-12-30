-- oink.industries
-- lua source: lua/zarev/vp/za0059/cmn_impact_tp14_00__grain_ice.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48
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
			r13 = (r4 * r4)
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = fma(r6, r6, r13)
			r13 = fma(r7, r7, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r9, r9, r16)
			r16 = fma(r10, r10, r13)
			r13 = sqrt(r15)
			r17 = fma(r11, r11, r14)
			r14 = sqrt(r16)
			r18 = mn(0.0, r12)
			r19 = sqrt(r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = (r13 > 0.0)
			r13 = A.ScaleAttr[1]
			r21 = (r14 > 0.0)
			r22 = (r19 > 0.0)
			r19 = r15
			r23 = r14
			r14 = r13
			if r20 then
				r24 = rsq(r15)
				r19 = r24
			end
			r24 = r19
			if r21 then
				r15 = rsq(r16)
				r16 = r15
			else
				r16 = 0
			end
			r15 = r16
			if r22 then
				r16 = rsq(r17)
				r17 = r16
			else
				r17 = 0
			end
			if (not r21) then
				r15 = 0
			end
			r16 = r15
			if (not r22) then
				r23 = 0
			end
			r25 = (r18 + r13)
			r13 = r23
			if (not r22) then
				r14 = 0
			end
			r23 = r14
			if r20 then
				r14 = (r19 * r4)
				r18 = r14
			else
				r18 = 0
			end
			if r20 then
				r14 = (r19 * r6)
				r26 = r14
			else
				r26 = 0
			end
			if r20 then
				r20 = (r19 * r9)
				r19 = r20
			else
				r19 = 0
			end
			if r21 then
				r20 = (r15 * r2)
				r14 = r20
			else
				r14 = 0
			end
			r20 = r14
			if r21 then
				r27 = (r15 * r7)
				r28 = r27
			else
				r28 = 0
			end
			if r21 then
				r21 = (r15 * r10)
				r16 = r21
			end
			if r22 then
				r21 = (r17 * r5)
				r23 = r21
			end
			if r22 then
				r21 = (r17 * r8)
				r13 = r21
			end
			if r22 then
				r21 = (r17 * r11)
				r24 = r21
			end
			r21 = r24
			if (not r22) then
				r21 = 0
			end
			r22 = (1.0 / r3)
			r3 = (r1 * r22)
			r22 = A.RandomAttr[2]
			r24 = A.RandomAttr[3]
			r17 = (r3 + 0)
			r15 = (r3 + (-0.31000000238418579))
			r27 = (r12 + r22)
			r29 = (r22 + r24)
			r30 = (r12 + r24)
			r31 = fma(r27, 0.5, (-0.5))
			r27 = fma(r29, 0.5, (-0.5))
			r29 = fma(r30, 0.5, (-0.5))
			r30 = (r12 * 2.0)
			r32 = floor(r30)
			r30 = (r22 * 2.0)
			r33 = (r32 < 0.0)
			r34 = (r33 and 1.0 or 0.0)
			r33 = floor(r30)
			r30 = (r32 > 0.0)
			r32 = (r30 and 1.0 or 0.0)
			r30 = (r3 + (-0.12999999523162842))
			r35 = fma(r17, 7.6490001549720814, 0)
			r36 = (r24 * 2.0)
			r37 = fma(r17, 7.6490001549720814, 0)
			r38 = floor(r36)
			r36 = fma(r17, 7.6490001549720814, 0)
			r17 = fma(0, r30, 0.9943699836730957)
			r39 = (r31 * 0)
			r31 = (r33 < 0.0)
			r40 = (r31 and 1.0 or 0.0)
			r31 = (r27 * 0)
			r27 = (r33 > 0.0)
			r33 = (r27 and 1.0 or 0.0)
			r27 = (r29 * 0)
			r29 = (0.0 - r34)
			r34 = (r29 + r32)
			r29 = (0.0 - r40)
			r40 = (r29 + r33)
			r29 = fma(0, r30, 0.9943699836730957)
			r33 = (r38 < 0.0)
			r32 = (r33 and 1.0 or 0.0)
			r33 = fma(0, r30, 0.9943699836730957)
			r30 = (r38 > 0.0)
			r38 = (r30 and 1.0 or 0.0)
			r30 = fma(r39, 2.0, 0.17453292012214661)
			r39 = fma(r31, 2.0, 0.17453292012214661)
			r31 = fma(r15, (-1.4411159233463533), 0.9943699836730957)
			r41 = fma(r27, 2.0, 0.17453292012214661)
			r27 = (r3 >= 0)
			r42 = (r27 and 1.0 or 0.0)
			r27 = (r3 >= 0.12999999523162842)
			r43 = (r27 and 1.0 or 0.0)
			r27 = (0.0 - r32)
			r32 = (r27 + r38)
			r38 = fma(r15, (-1.4411159233463533), 0.9943699836730957)
			r27 = fma(r15, (-1.4411159233463533), 0.9943699836730957)
			r15 = fma(r42, 0, 0)
			r44 = (0.0 - r43)
			r45 = fma(r42, r44, r42)
			r44 = fma(r42, 0, 0)
			r46 = fma(r42, 0, 0)
			r42 = fma(r35, r45, r15)
			r35 = fma(r37, r45, r46)
			r37 = (r3 >= 0.31000000238418579)
			r46 = (r37 and 1.0 or 0.0)
			r37 = (r3 >= 1)
			r3 = (r37 and 1.0 or 0.0)
			r37 = fma(r36, r45, r44)
			r36 = (r34 * 1)
			r34 = (r1 + D[2][4])
			r44 = (0.0 - r46)
			r45 = fma(r43, r44, r43)
			r44 = (r40 * 1)
			r40 = A.InitRotateAttr[1]
			r43 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r47 = (r32 * 1)
			r32 = (0.0 - r3)
			r48 = fma(r46, r32, r46)
			r46 = fma(r29, r45, r42)
			r42 = A.ScaleAttr[2]
			r29 = fma(r33, r45, r35)
			r33 = fma(r17, r45, r37)
			r17 = fma(r31, r48, r46)
			r46 = (r30 * r44)
			r31 = fma(r38, r48, r29)
			r29 = fma(r27, r48, r33)
			r27 = fma(r46, (-2.0), r30)
			r30 = (r39 * r47)
			r46 = fma(r30, (-2.0), r39)
			r30 = (r47 * r43)
			r47 = (r41 * r36)
			r39 = (r44 * r40)
			r44 = fma(r30, (-2.0), r43)
			r43 = fma(r47, (-2.0), r41)
			r47 = fma(r39, (-2.0), r40)
			r39 = (r36 * r15)
			r36 = fma(r39, (-2.0), r15)
			r15 = (r34 * (-0.10469736757103847))
			r39 = exp2(r15)
			r15 = fma((-13.779668519565341), r39, 13.779668519565341)
			r39 = (0.0 - r15)
			r15 = (r34 + r39)
			r39 = (r15 * 14.285715745420021)
			r15 = (r39 * 0.0023999998811632395)
			r39 = (r15 * 0)
			r40 = (r15 * (-1))
			r41 = (r15 * 0)
			r15 = (r40 * r28)
			r30 = (r40 * r13)
			r48 = (r40 * r26)
			r40 = fma(r3, 0, r17)
			r17 = fma(r3, 0, r31)
			r31 = fma(r3, 0, r29)
			r29 = fma(r14, r39, r15)
			r15 = fma(r39, r23, r30)
			r30 = fma(r39, r18, r48)
			r39 = (r12 + (-0.5))
			r12 = (r22 + (-0.5))
			r22 = (r34 * (-0.10469736757103847))
			r34 = exp2(r22)
			r22 = fma(r34, (-14.285715745420021), 14.285715745420021)
			r34 = fma(r12, 6.2831854820251465, r44)
			r12 = A.ScaleAttr[3]
			r44 = A.ScaleAttr[4]
			r48 = fma(r39, 6.2831854820251465, r47)
			r47 = A.LocalVecAttr[1]
			r39 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r33 = (r24 + (-0.5))
			r24 = fma(r46, r1, r34)
			r46 = fma(r27, r1, r48)
			r48 = fma(r33, 6.2831854820251465, r36)
			r33 = A.LocalPosAttr[1]
			r36 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r34 = fma(r41, r16, r29)
			r29 = fma(r43, r1, r48)
			r43 = fma(r41, r19, r30)
			r30 = fma(r41, r21, r15)
			r41 = (r25 * r40)
			r40 = (r17 * r42)
			r42 = (r31 * r12)
			r12 = fma(r22, r39, r34)
			r34 = fma(r22, r3, r30)
			r30 = fma(r22, r47, r43)
			K[16] = (r41 * D[3][2])
			r41 = fma(r12, r44, r36)
			r36 = fma(r34, r44, r27)
			r27 = fma(r30, r44, r33)
			K[19] = (r40 * D[3][3])
			K[20] = (r42 * D[3][4])
			r42 = (r1 * (-0.10469736757103847))
			r40 = exp2(r42)
			r42 = fma((-13.779668519565341), r40, 13.779668519565341)
			r40 = (0.0 - r42)
			r42 = (r1 + r40)
			r40 = (r42 * 14.285715745420021)
			r42 = (r40 * 0.0023999998811632395)
			r40 = (r42 * 0)
			r44 = (r42 * (-1))
			r33 = (r42 * 0)
			r42 = sin(r24)
			r22 = (r44 * r26)
			r26 = cos(r24)
			r24 = (r44 * r28)
			r43 = sin(r46)
			r31 = (r44 * r13)
			r44 = cos(r46)
			r46 = cos(r29)
			r17 = fma(r40, r18, r22)
			r18 = fma(r14, r40, r24)
			r24 = fma(r40, r23, r31)
			r40 = (r1 * (-0.10469736757103847))
			r31 = exp2(r40)
			r40 = fma(r31, (-14.285715745420021), 14.285715745420021)
			r31 = (r42 * r44)
			r22 = (r42 * r43)
			r25 = (r42 * r46)
			r42 = (r26 * r46)
			r15 = (r43 * r46)
			r48 = (r44 * r46)
			r46 = (r27 * r4)
			r38 = (r26 * r44)
			r44 = (r26 * r43)
			r26 = (r27 * r6)
			r43 = fma(r33, r16, r18)
			r18 = fma(r33, r19, r17)
			r17 = sin(r29)
			r29 = (r27 * r9)
			r27 = fma(r41, r7, r26)
			r26 = fma(r41, r10, r29)
			r29 = fma(r41, r2, r46)
			r41 = (0.0 - r31)
			r46 = fma(r17, r44, r41)
			r41 = fma(r33, r21, r24)
			r33 = (0.0 - r44)
			r44 = fma(r17, r31, r33)
			r31 = A.EmtMat0Attr[4]
			r33 = fma(r17, r38, r22)
			r24 = A.EmtMat1Attr[4]
			r19 = A.EmtMat2Attr[4]
			r37 = fma(r17, r22, r38)
			r22 = (r1 < 0.0010000000474974513)
			r1 = fma(r36, r5, r29)
			r29 = fma(r36, r11, r26)
			r26 = fma(r36, r8, r27)
			r36 = fma(r40, r3, r41)
			K[14] = (r1 + r31)
			r31 = fma(r40, r39, r43)
			r43 = fma(r40, r47, r18)
			r40 = r43
			r43 = r31
			r31 = r36
			if r22 then
				r22 = (r47 * r47)
				r36 = fma(r39, r39, r22)
				r22 = fma(r3, r3, r36)
				r36 = rsq(r22)
				r22 = (r36 * r47)
				r47 = (r36 * r39)
				r39 = (r36 * r3)
				r36 = fma(r22, (-0.0010000000474974513), r30)
				r22 = fma(r47, (-0.0010000000474974513), r12)
				r47 = fma(r39, (-0.0010000000474974513), r34)
				r40 = r36
				r43 = r22
				r31 = r47
			end
			r47 = (0.0 - r40)
			r40 = (r30 + r47)
			r47 = (0.0 - W[17][1])
			r22 = (K[14] + r47)
			r47 = (0.0 - r43)
			r43 = (r12 + r47)
			K[18] = (r26 + r24)
			r26 = (r40 * r4)
			r24 = (r40 * r9)
			r47 = (r22 * r22)
			r22 = (r40 * r6)
			r40 = (0.0 - r31)
			r31 = (r34 + r40)
			r40 = fma(r43, r2, r26)
			r26 = (0.0 - W[17][2])
			r36 = (K[18] + r26)
			r26 = fma(r43, r10, r24)
			r24 = fma(r43, r7, r22)
			K[7] = (r29 + r19)
			r19 = fma(r31, r5, r40)
			r40 = fma(r36, r36, r47)
			r47 = fma(r31, r8, r24)
			r24 = fma(r31, r11, r26)
			r26 = (0.0 + r19)
			r19 = (0.0 - W[17][3])
			r31 = (K[7] + r19)
			r19 = (0.0 + r47)
			r47 = (0.0 + r24)
			r24 = (r26 * r26)
			r36 = fma(r19, r19, r24)
			r24 = fma(r31, r31, r40)
			r31 = fma(r47, r47, r36)
			r36 = sqrt(r31)
			r31 = r26
			r26 = r47
			r47 = r19
			r19 = (r36 < 0.0010000000474974513)
			if r19 then
				r19 = (r30 * r9)
				r9 = (r30 * r6)
				r6 = (r30 * r4)
				r30 = fma(r12, r10, r19)
				r19 = fma(r12, r7, r9)
				r9 = fma(r12, r2, r6)
				r6 = fma(r34, r11, r30)
				r30 = fma(r34, r8, r19)
				r19 = fma(r34, r5, r9)
				r5 = (0.0 + r6)
				r6 = (0.0 + r30)
				r30 = (0.0 + r19)
				r31 = r30
				r26 = r5
				r47 = r6
			end
			r6 = sqrt(r24)
			r24 = (r31 * r31)
			r5 = (r26 * r28)
			r30 = (r47 * r16)
			r19 = fma(r47, r47, r24)
			r24 = mn(r6, 8)
			r6 = (r5 == r30)
			r5 = fma(r26, r26, r19)
			r19 = rsq(r5)
			r5 = r16
			r30 = r28
			if r6 then
				r34 = fma(r23, 0.0010000000474974513, r14)
				r20 = r34
			end
			if r6 then
				r34 = fma(r21, 0.0010000000474974513, r16)
				r5 = r34
			end
			if r6 then
				r6 = fma(r13, 0.0010000000474974513, r28)
				r30 = r6
			end
			r6 = (r19 * r47)
			r47 = (r19 * r31)
			r31 = (r19 * r26)
			r19 = (0.0 - r5)
			r26 = (r6 * r19)
			r19 = (0.0 - r20)
			r28 = (r31 * r19)
			r19 = (0.0 - r30)
			r13 = (0.0 - r26)
			r26 = fma(r31, r19, r13)
			r13 = (0.0 - r30)
			r30 = (r47 * r13)
			r13 = (0.0 - r5)
			r5 = (0.0 - r28)
			r28 = fma(r47, r13, r5)
			r5 = (r26 * r26)
			r13 = (0.0 - r20)
			r20 = (0.0 - r30)
			r30 = fma(r6, r13, r20)
			r20 = fma(r28, r28, r5)
			r5 = fma(r30, r30, r20)
			r20 = rsq(r5)
			K[21] = (r24 * 0.125)
			r24 = (r48 * r6)
			r5 = (r28 * r20)
			r28 = (r26 * r20)
			r26 = (r33 * r47)
			r13 = (r30 * r20)
			r20 = (r33 * r6)
			r30 = (r48 * r47)
			r19 = (r48 * r31)
			r48 = (r33 * r31)
			r33 = fma(r42, r28, r26)
			r26 = (r6 * r13)
			r34 = fma(r42, r5, r20)
			r20 = (r44 * r47)
			r16 = fma(r42, r13, r48)
			r42 = (r47 * r5)
			r48 = (0.0 - r28)
			r21 = fma(r17, r48, r30)
			r48 = (r31 * r28)
			r30 = (0.0 - r26)
			r26 = fma(r31, r5, r30)
			r30 = fma(r25, r28, r20)
			r20 = (0.0 - r5)
			r23 = fma(r17, r20, r24)
			r24 = (0.0 - r42)
			r42 = fma(r6, r28, r24)
			r28 = (0.0 - r13)
			r24 = fma(r17, r28, r19)
			r17 = (0.0 - r48)
			r48 = fma(r47, r13, r17)
			K[9] = fma(r15, r26, r21)
			r21 = (r44 * r6)
			K[8] = fma(r37, r26, r30)
			K[11] = fma(r46, r26, r33)
			r33 = (r44 * r31)
			K[10] = fma(r15, r48, r23)
			r23 = fma(r25, r5, r21)
			K[22] = fma(r15, r42, r24)
			K[12] = fma(r46, r48, r34)
			K[17] = fma(r37, r48, r23)
			r23 = fma(r25, r13, r33)
			K[13] = fma(r46, r42, r16)
			K[15] = fma(r37, r42, r23)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[16] * r8)
			r8 = (K[19] * r5)
			r5 = (K[20] * r7)
			r7 = (r8 * K[9])
			r9 = (r8 * K[10])
			r10 = fma(r6, K[11], r7)
			r7 = (r8 * K[22])
			r8 = fma(r6, K[12], r9)
			r9 = fma(r5, K[8], r10)
			r10 = fma(r6, K[13], r7)
			r6 = fma(r5, K[17], r8)
			r8 = (0.0 + r9)
			r9 = fma(r5, K[15], r10)
			r5 = (0.0 + r6)
			r6 = fma(K[21], r8, K[14])
			r8 = (0.0 + r9)
			r9 = fma(K[21], r5, K[18])
			r5 = (r6 * W[0][1])
			r10 = (r6 * W[1][1])
			r7 = fma(K[21], r8, K[7])
			r8 = fma(r9, W[0][2], r5)
			r5 = (r6 * W[2][1])
			r11 = fma(r9, W[1][2], r10)
			r10 = fma(r7, W[0][3], r8)
			r8 = fma(r9, W[2][2], r5)
			r5 = fma(r7, W[1][3], r11)
			r11 = (r10 + W[0][4])
			r10 = fma(r7, W[2][3], r8)
			r8 = (r5 + W[1][4])
			r5 = (r11 * W[6][1])
			r12 = (r10 + W[2][4])
			r10 = (r11 * W[7][1])
			r11 = fma(r8, W[6][2], r5)
			r5 = (r12 + 0)
			r12 = fma(r8, W[7][2], r10)
			r10 = (r6 * W[11][1])
			r8 = fma(r5, W[6][3], r11)
			r11 = fma(r5, W[7][3], r12)
			r12 = (r6 * W[3][1])
			r5 = fma(r9, W[11][2], r10)
			r10 = fma(r9, W[3][2], r12)
			r12 = fma(r7, W[3][3], r10)
			r10 = (r6 * W[8][1])
			r13 = (r12 + W[3][4])
			r12 = (r6 * W[9][1])
			r6 = fma(r7, W[11][3], r5)
			r5 = fma(r9, W[8][2], r10)
			r10 = fma(r13, W[7][4], r11)
			r11 = fma(r13, W[6][4], r8)
			r13 = (1.0 / r10)
			r10 = fma(r9, W[9][2], r12)
			r9 = fma(r7, W[8][3], r5)
			r5 = fma(r7, W[9][3], r10)
			r7 = (r11 * r13)
			r11 = (r6 + W[11][4])
			r6 = (r9 + W[8][4])
			r9 = (r5 + W[9][4])
			r5 = (r7 * r11)
			r4 = r6
			r3 = r9
			r1 = r5
			r2 = r11
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

